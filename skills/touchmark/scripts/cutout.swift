// Lifts the main thing out of a photo, with a clean edge and no background.
// swift cutout.swift <photo> <out.png> [longest side, default 1000]
// Needs macOS 14 or later. Prints which sides the thing is cut off at.
import CoreImage
import CoreImage.CIFilterBuiltins
import Foundation
import Vision

func fail(_ message: String) -> Never {
  FileHandle.standardError.write(Data((message + "\n").utf8))
  exit(1)
}

let arguments = CommandLine.arguments
guard arguments.count >= 3 else { fail("usage: swift cutout.swift <photo> <out.png> [longest side]") }
let longestSide = arguments.count > 3 ? Double(arguments[3]) ?? 1000 : 1000
guard
  let photo = CIImage(
    contentsOf: URL(fileURLWithPath: arguments[1]), options: [.applyOrientationProperty: true])
else { fail("can't open \(arguments[1])") }

let request = VNGenerateForegroundInstanceMaskRequest()
let handler = VNImageRequestHandler(ciImage: photo)
do { try handler.perform([request]) } catch { fail("can't read the photo: \(error)") }
guard let found = request.results?.first else { fail("no clear subject in this photo") }
guard let mask = try? found.generateScaledMaskForImage(forInstances: found.allInstances, from: handler)
else { fail("can't cut this photo") }

// Pull the edge in a little, so no line of old background stays around it.
let whole = photo.extent
let inset = max(1, whole.width / 1100)
let tight = CIImage(cvPixelBuffer: mask).clampedToExtent()
  .applyingFilter("CIMorphologyMinimum", parameters: ["inputRadius": inset])
  .applyingFilter("CIGaussianBlur", parameters: ["inputRadius": inset * 0.6])
  .cropped(to: whole)
let blend = CIFilter.blendWithMask()
blend.inputImage = photo
blend.maskImage = tight
blend.backgroundImage = CIImage(color: .clear).cropped(to: whole)
guard let cut = blend.outputImage else { fail("can't cut this photo") }

// Find the box around it by looking at a small copy of the mask.
let context = CIContext()
let small = 400.0 / whole.width
let preview = tight.transformed(by: CGAffineTransform(scaleX: small, y: small))
let columns = 400
let rows = max(1, Int(preview.extent.height.rounded(.down)))
var pixels = [UInt8](repeating: 0, count: columns * rows * 4)
context.render(
  preview, toBitmap: &pixels, rowBytes: columns * 4,
  bounds: CGRect(x: 0, y: 0, width: columns, height: rows), format: .RGBA8,
  colorSpace: CGColorSpace(name: CGColorSpace.sRGB))
var left = columns, right = -1, top = rows, bottom = -1
for y in 0..<rows {
  for x in 0..<columns where pixels[(y * columns + x) * 4] > 40 {
    left = min(left, x); right = max(right, x); top = min(top, y); bottom = max(bottom, y)
  }
}
guard right >= 0 else { fail("no clear subject in this photo") }
let edge = 3
let cutOff = [
  left < edge ? "left" : nil, right >= columns - edge ? "right" : nil,
  top < edge ? "top" : nil, bottom >= rows - edge ? "bottom" : nil,
].compactMap { $0 }

let box = CGRect(
  x: Double(left - 1) / small, y: Double(rows - bottom - 2) / small,
  width: Double(right - left + 3) / small, height: Double(bottom - top + 3) / small
).intersection(whole)
let scale = min(1, longestSide / max(box.width, box.height))
let resize = CIFilter.lanczosScaleTransform()
resize.inputImage = cut.cropped(to: box)
resize.scale = Float(scale)
resize.aspectRatio = 1
guard let result = resize.outputImage, let space = CGColorSpace(name: CGColorSpace.sRGB) else { fail("can't scale the picture") }
do {
  try context.writePNGRepresentation(
    of: result, to: URL(fileURLWithPath: arguments[2]), format: .RGBA8, colorSpace: space)
} catch { fail("can't write \(arguments[2]): \(error)") }
print(
  "\(Int(result.extent.width))x\(Int(result.extent.height)), cut off at: "
    + (cutOff.isEmpty ? "no side" : cutOff.joined(separator: ", ")))
