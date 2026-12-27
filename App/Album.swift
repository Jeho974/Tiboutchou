import CoreText
import SwiftUI
import UniformTypeIdentifiers

struct Album: FileDocument {
  static var readableContentTypes: [UTType] { [.pdf] }
  let bytes: Data
  init(configuration: ReadConfiguration) throws {
    guard let data = configuration.file.regularFileContents else {
      throw CocoaError(.fileReadCorruptFile)
    }
    bytes = data
  }
  func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
    FileWrapper(regularFileWithContents: bytes)
  }

  @MainActor init(entries: [Entry]) {
    let page = CGRect(x: 0, y: 0, width: 595, height: 842)
    let ink = UIColor(red: 0.36, green: 0.13, blue: 0.26, alpha: 1)
    bytes = UIGraphicsPDFRenderer(bounds: page).pdfData { pdf in
      var number = 0
      for entry in entries.sorted(by: { $0.date < $1.date }) {
        autoreleasepool {
          let picture = entry.photo.flatMap { UIImage(data: $0) }
          let body = NSAttributedString(
            string: entry.title,
            attributes: [.font: UIFont.systemFont(ofSize: 16), .foregroundColor: UIColor.black])
          let frames = CTFramesetterCreateWithAttributedString(body)
          var start = 0
          repeat {
            pdf.beginPage()
            number += 1
            let cg = pdf.cgContext
            cg.setFillColor(UIColor(red: 1, green: 0.97, blue: 0.95, alpha: 1).cgColor)
            cg.fill(page)
            let header = entry.date.formatted(
              .dateTime.locale(Locale(identifier: "fr_FR")).day().month(.wide).year())
            header.draw(
              at: CGPoint(x: 42, y: 40),
              withAttributes: [
                .font: UIFont.systemFont(ofSize: 25, weight: .semibold), .foregroundColor: ink,
              ])
            "Tiboutchou   ·   \(number)".draw(
              at: CGPoint(x: 42, y: 794),
              withAttributes: [.font: UIFont.systemFont(ofSize: 12), .foregroundColor: ink])
            var top: CGFloat = 102
            if start == 0, let picture {
              let ratio = min(511 / picture.size.width, 410 / picture.size.height)
              let w = picture.size.width * ratio
              let h = picture.size.height * ratio
              picture.draw(in: CGRect(x: (595 - w) / 2, y: top, width: w, height: h))
              top += h + 24
            }
            if start == 0, let kg = entry.value {
              "\(kg.formatted()) kg".draw(
                at: CGPoint(x: 42, y: top),
                withAttributes: [.font: UIFont.boldSystemFont(ofSize: 17), .foregroundColor: ink])
              top += 36
            }
            if body.length == 0 { break }
            cg.saveGState()
            cg.textMatrix = .identity
            cg.translateBy(x: 0, y: 842)
            cg.scaleBy(x: 1, y: -1)
            let region = CGPath(
              rect: CGRect(x: 42, y: 72, width: 511, height: 770 - top), transform: nil)
            let frame = CTFramesetterCreateFrame(
              frames, CFRange(location: start, length: 0), region, nil)
            CTFrameDraw(frame, cg)
            cg.restoreGState()
            let visible = CTFrameGetVisibleStringRange(frame).length
            guard visible > 0 else { break }
            start += visible
          } while start < body.length
        }
      }
    }
  }
}
