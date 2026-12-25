// SPDX-License-Identifier: Apache-2.0

import Foundation
import UIKit
import SwiftUI
import CoreText

// Arguments: a mode and the repository. docs/spec/UIKit/system-font-fallback.md.
let mode = CommandLine.arguments[1]
let repository = URL(fileURLWithPath: CommandLine.arguments[2])
for file in ["liberation-fonts/LiberationSans-Regular.ttf", "liberation-fonts/LiberationSans-Bold.ttf",
             "biz-udgothic/BIZUDGothic-Regular.ttf", "biz-udgothic/BIZUDGothic-Bold.ttf"] {
    let url = repository.appendingPathComponent("ThirdParty/" + file)
    precondition(CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil))
}
let latin = "Tokyo "
let japanese = "東京のかなカナ"
let mixed = latin + japanese
func size(_ text: String, _ font: UIFont) -> CGSize {
    (text as NSString).size(withAttributes: [.font: font])
}
func line(_ text: String, _ name: String) -> CTLine {
    CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [
        NSAttributedString.Key(kCTFontAttributeName): CTFontCreateWithName(name, 17, nil)]))
}
func width(_ line: CTLine) -> Double { CTLineGetTypographicBounds(line, nil, nil, nil) }
func close(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.001 }

if mode == "named" {
    print(size(mixed, UIFont(name: "LiberationSans", size: 17)!))
} else if mode == "system" {
    print(size(mixed, UIFont.systemFont(ofSize: 17)))
} else {
    precondition(mode == "verify")
    for (system, latinName, japaneseName) in [
        (UIFont.systemFont(ofSize: 17), "LiberationSans", "BIZUDGothic-Regular"),
        (UIFont.boldSystemFont(ofSize: 17), "LiberationSans-Bold", "BIZUDGothic-Bold"),
    ] {
        let latinFont = UIFont(name: latinName, size: 17)!
        let japaneseFont = UIFont(name: japaneseName, size: 17)!
        let measured = size(mixed, system)
        precondition(close(measured.width, size(latin, latinFont).width + size(japanese, system).width))
        // The face by name takes one em for each of the seven kana and kanji. The system font
        // sets the two kanji and the five kana as narrow as iOS does at 17.
        precondition(close(size(japanese, japaneseFont).width, 7 * 17))
        precondition(close(size(japanese, system).width, 17 * (2 * 1019.0 / 1028 + 5 * 2067.0 / 2179)))
        precondition(measured.height == system.lineHeight)
        precondition(size(latin, system).width == size(latin, latinFont).width)
    }
    let system = line(mixed, "no font of this name")
    precondition(close(CGFloat(width(system)),
                       CGFloat(width(line(latin, "LiberationSans")) + width(line(japanese, "BIZUDGothic-Regular")))))
    precondition(CTLineGetGlyphCount(system) == 13)
    // Ascent, descent and leading are the largest among the faces that serve the line, and no others.
    func metrics(_ line: CTLine) -> [CGFloat] {
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        _ = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
        return [ascent, descent, leading]
    }
    let latinMetrics = metrics(line(latin, "LiberationSans"))
    let japaneseMetrics = metrics(line(japanese, "BIZUDGothic-Regular"))
    precondition(latinMetrics != japaneseMetrics)
    precondition(metrics(line(japanese, "no font of this name")) == japaneseMetrics)
    // The Latin part of an unknown name has Helvetica's metrics (japanese_ctline_17), not the face's.
    let helvetica = metrics(line(latin, "no font of this name"))
    precondition(zip(helvetica, [13.090332, 3.909668, 0]).allSatisfy { close($0, $1) })
    precondition(helvetica != latinMetrics)
    precondition(metrics(system) == zip(helvetica, japaneseMetrics).map { max($0, $1) })
    MainActor.assumeIsolated {
        let host = UIHostingController(rootView: Text(mixed).font(.body))
        let fitted = host.sizeThatFits(in: CGSize(width: 1000, height: 1000))
        let expected = size(mixed, UIFont.preferredFont(forTextStyle: .body)).width
        precondition(fitted.width >= expected && fitted.width - expected < 0.34, "\(fitted) \(expected)")
    }
    print("fallback verified")
}
