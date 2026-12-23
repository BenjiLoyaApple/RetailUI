import CoreImage
import Vision

extension ProductCutout {
    private static let leftoverThreshold: UInt8 = 249
    private static let minLeftoverShare = 0.05

    @concurrent
    static func subject(of image: CGImage) async throws -> CGImage? {
        let handler = ImageRequestHandler(image)
        guard let observation = try await handler.perform(GenerateForegroundInstanceMaskRequest()) else { return nil }
        let buffer = try observation.generateMaskedImage(
            for: observation.allInstances,
            imageFrom: handler,
            croppedToInstancesExtent: false
        )

        let output = CIImage(cvPixelBuffer: buffer)
        guard let masked = CIContext().createCGImage(output, from: output.extent) else { return nil }
        let width = masked.width
        let height = masked.height
        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        context.draw(masked, in: CGRect(x: 0, y: 0, width: width, height: height))
        guard let data = context.data else { return nil }
        let pixels = data.assumingMemoryBound(to: UInt8.self)

        clearLeftovers(pixels, width: width, height: height)

        var minX = width, maxX = -1, minY = height, maxY = -1
        for y in 0..<height {
            for x in 0..<width where pixels[(y * width + x) * 4 + 3] >= 128 {
                minX = min(minX, x)
                maxX = max(maxX, x)
                minY = min(minY, y)
                maxY = max(maxY, y)
            }
        }
        guard minX < maxX, minY < maxY else { return nil }
        return context.makeImage()?.cropping(to: CGRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1))
    }

    private static func clearLeftovers(_ pixels: UnsafeMutablePointer<UInt8>, width: Int, height: Int) {
        var isOutside = [Bool](repeating: false, count: width * height)
        var queue: [Int] = []
        var subjectCount = 0
        var leftoverCount = 0

        func visit(_ index: Int) {
            guard !isOutside[index] else { return }
            let offset = index * 4
            let isSubject = pixels[offset + 3] >= 128
            guard !isSubject || min(pixels[offset], pixels[offset + 1], pixels[offset + 2]) >= leftoverThreshold else { return }
            isOutside[index] = true
            if isSubject { leftoverCount += 1 }
            queue.append(index)
        }

        for index in 0..<(width * height) where pixels[index * 4 + 3] >= 128 { subjectCount += 1 }
        for x in 0..<width {
            visit(x)
            visit((height - 1) * width + x)
        }
        for y in 0..<height {
            visit(y * width)
            visit(y * width + width - 1)
        }
        while let index = queue.popLast() {
            let x = index % width
            if x > 0 { visit(index - 1) }
            if x < width - 1 { visit(index + 1) }
            if index >= width { visit(index - width) }
            if index < (height - 1) * width { visit(index + width) }
        }

        guard Double(leftoverCount) > Double(subjectCount) * minLeftoverShare else { return }
        for index in isOutside.indices where isOutside[index] {
            for channel in 0..<4 { pixels[index * 4 + channel] = 0 }
        }
    }
}
