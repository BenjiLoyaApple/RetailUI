import CoreGraphics
import Testing
@testable import RetailUI

struct ProductCutoutTests {
    private func image(background: CGFloat) throws -> CGImage {
        let context = try #require(CGContext(
            data: nil,
            width: 60,
            height: 60,
            bitsPerComponent: 8,
            bytesPerRow: 240,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.setFillColor(red: background, green: background, blue: background, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 60, height: 60))
        context.setFillColor(red: 0, green: 0, blue: 0, alpha: 1)
        context.fill(CGRect(x: 10, y: 10, width: 40, height: 40))
        context.setFillColor(red: background, green: background, blue: background, alpha: 1)
        context.fill(CGRect(x: 25, y: 25, width: 10, height: 10))
        return try #require(context.makeImage())
    }

    private func alpha(of image: CGImage, x: Int, y: Int) throws -> UInt8 {
        var pixel = [UInt8](repeating: 0, count: 4)
        let context = try #require(CGContext(
            data: &pixel,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: -x, y: -y, width: image.width, height: image.height))
        return pixel[3]
    }

    @Test(arguments: [1, 0.96])
    func removesLightBackgroundAndHoles(background: CGFloat) async throws {
        // Given
        let photo = try image(background: background)

        // When
        let cutout = try #require(await ProductCutout.makeTransparent(from: photo))

        // Then
        #expect(cutout.width == 40)
        #expect(cutout.height == 40)
        #expect(try alpha(of: cutout, x: 20, y: 20) == 0)
        #expect(try alpha(of: cutout, x: 5, y: 5) == 255)
    }

    @Test func keepsPhotoWithDarkBackground() async throws {
        // Given
        let photo = try image(background: 0.4)

        // When
        let cutout = await ProductCutout.makeTransparent(from: photo)

        // Then
        #expect(cutout == nil)
    }
}
