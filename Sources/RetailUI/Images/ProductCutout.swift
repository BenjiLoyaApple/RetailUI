import CoreGraphics

/// Cuts a product out of the light background of its photo.
///
/// The components use it for you. Set it up once when the app starts:
///
/// ```swift
/// ProductCutout.loader = { url in await MyImageLoader.image(for: url)?.cgImage }
/// ```
///
/// Call the functions below only when you need the picture itself. A photo with a dark or busy background
/// has nothing to cut and stays as it is.
public enum ProductCutout {
    private static let lightestBackground = 215
    private static let productThreshold = 243
    private static let minHoleShare = 0.005
    private static let noiseThreshold: UInt8 = 235
    private static let noiseWidth = 4
    private static let edgeWidth = 2

    /// Whitens the background and crops the photo to the product. Cheap: draw the result with the multiply blend mode on a light surface.
    ///
    /// - Returns: The picture, or `nil` when the background isn't light.
    @concurrent
    public static func make(from image: CGImage) async -> CGImage? {
        let width = image.width
        let height = image.height
        guard width > 2, height > 2, let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ) else { return nil }
        context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        guard let data = context.data else { return nil }
        let pixels = data.assumingMemoryBound(to: UInt8.self)

        let corners = [0, width - 1, (height - 1) * width, height * width - 1]
        let background = (0..<3).map { channel in
            corners.map { Int(pixels[$0 * 4 + channel]) }.min() ?? 255
        }
        guard background.allSatisfy({ $0 >= lightestBackground }) else { return nil }

        let levels = background.map { white in
            (0...255).map { UInt8(min(255, $0 * 264 / white)) }
        }
        var minX = width, maxX = 0, minY = height, maxY = 0
        for y in 0..<height {
            for x in 0..<width {
                let offset = (y * width + x) * 4
                var darkest = 255
                for channel in 0..<3 {
                    let value = levels[channel][Int(pixels[offset + channel])]
                    pixels[offset + channel] = value
                    darkest = min(darkest, Int(value))
                }
                if darkest < productThreshold {
                    minX = min(minX, x)
                    maxX = max(maxX, x)
                    minY = min(minY, y)
                    maxY = max(maxY, y)
                }
            }
        }
        guard minX < maxX, minY < maxY else { return nil }
        return context.makeImage()?.cropping(to: CGRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1))
    }

    /// Removes the light background, including the one inside holes, and crops the photo to the product.
    ///
    /// - Returns: A picture with a transparent background, or `nil` when the background isn't light.
    @concurrent
    public static func makeTransparent(from image: CGImage) async -> CGImage? {
        guard let cutout = removeBackground(from: image) else { return nil }
        return removeBackground(from: cutout) ?? cutout
    }

    private static func removeBackground(from image: CGImage) -> CGImage? {
        let width = image.width
        let height = image.height
        let count = width * height
        guard width > 2, height > 2, let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        guard let data = context.data else { return nil }
        let pixels = data.assumingMemoryBound(to: UInt8.self)

        let corners = [0, width - 1, count - width, count - 1]
        guard corners.allSatisfy({ pixels[$0 * 4 + 3] == 255 }) else { return nil }
        let background = (0..<3).map { channel in
            corners.map { Int(pixels[$0 * 4 + channel]) }.min() ?? 255
        }
        guard background.allSatisfy({ $0 >= lightestBackground }) else { return nil }

        let levels = background.flatMap { white in
            (0...255).map { UInt8(min(255, $0 * 258 / white)) }
        }
        let isRemoved = UnsafeMutablePointer<Bool>.allocate(capacity: count)
        let isPending = UnsafeMutablePointer<Bool>.allocate(capacity: count)
        defer {
            isRemoved.deallocate()
            isPending.deallocate()
        }
        isRemoved.initialize(repeating: false, count: count)
        for index in 0..<count {
            let pixel = pixels + index * 4
            guard pixel[3] == 255 else {
                isPending[index] = true
                continue
            }
            pixel[0] = levels[Int(pixel[0])]
            pixel[1] = levels[256 + Int(pixel[1])]
            pixel[2] = levels[512 + Int(pixel[2])]
            isPending[index] = min(pixel[0], pixel[1], pixel[2]) == 255
        }

        var region: [Int] = []
        for start in 0..<count where isPending[start] {
            region.removeAll(keepingCapacity: true)
            region.append(start)
            isPending[start] = false
            var touchesBorder = false
            var next = 0

            func visit(_ index: Int) {
                guard isPending[index] else { return }
                isPending[index] = false
                region.append(index)
            }

            while next < region.count {
                let index = region[next]
                next += 1
                let x = index % width
                if x > 0 { visit(index - 1) } else { touchesBorder = true }
                if x < width - 1 { visit(index + 1) } else { touchesBorder = true }
                if index >= width { visit(index - width) } else { touchesBorder = true }
                if index < count - width { visit(index + width) } else { touchesBorder = true }
            }

            guard touchesBorder || Double(region.count) > Double(count) * minHoleShare else { continue }
            for index in region { isRemoved[index] = true }
        }

        for step in 0..<(noiseWidth + edgeWidth) {
            region.removeAll(keepingCapacity: true)
            for index in 0..<count where !isRemoved[index] {
                let pixel = pixels + index * 4
                guard step >= noiseWidth || min(pixel[0], pixel[1], pixel[2]) >= noiseThreshold else { continue }
                let x = index % width
                if (x > 0 && isRemoved[index - 1])
                    || (x < width - 1 && isRemoved[index + 1])
                    || (index >= width && isRemoved[index - width])
                    || (index < count - width && isRemoved[index + width]) {
                    region.append(index)
                }
            }
            for index in region { isRemoved[index] = true }
        }

        var minX = width, maxX = -1, minY = height, maxY = -1
        for index in 0..<count {
            let pixel = pixels + index * 4
            if isRemoved[index], pixel[3] == 255 {
                let white = min(pixel[0], pixel[1], pixel[2])
                for channel in 0..<3 { pixel[channel] -= white }
                pixel[3] = 255 - white
            }
            guard pixel[3] > 20 else { continue }
            let x = index % width
            let y = index / width
            minX = min(minX, x)
            maxX = max(maxX, x)
            minY = min(minY, y)
            maxY = max(maxY, y)
        }
        guard minX < maxX, minY < maxY else { return nil }
        return context.makeImage()?.cropping(to: CGRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1))
    }
}
