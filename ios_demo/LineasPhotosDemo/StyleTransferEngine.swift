import CoreImage
import UIKit

struct StyleTransferEngine {
    private let context = CIContext()

    func applyStyle(to image: UIImage, style: StyleOption, intensity: Double) -> UIImage? {
        guard let inputCIImage = CIImage(image: image) else {
            return nil
        }

        guard let styleFilter = CIFilter(name: style.filterName) else {
            return image
        }

        styleFilter.setValue(inputCIImage, forKey: kCIInputImageKey)
        let styledImage = styleFilter.outputImage ?? inputCIImage

        let blended = blend(original: inputCIImage, styled: styledImage, intensity: intensity)

        guard let cgImage = context.createCGImage(blended, from: blended.extent) else {
            return image
        }

        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }

    private func blend(original: CIImage, styled: CIImage, intensity: Double) -> CIImage {
        let clampedIntensity = max(0, min(intensity, 1))
        let maskColor = CIColor(red: 0, green: 0, blue: 0, alpha: clampedIntensity)
        let maskImage = CIImage(color: maskColor).cropped(to: original.extent)

        guard let blendFilter = CIFilter(name: "CIBlendWithAlphaMask") else {
            return styled
        }

        blendFilter.setValue(styled, forKey: kCIInputImageKey)
        blendFilter.setValue(original, forKey: kCIInputBackgroundImageKey)
        blendFilter.setValue(maskImage, forKey: kCIInputMaskImageKey)

        return blendFilter.outputImage ?? styled
    }
}
