// SPDX-License-Identifier: Apache-2.0
import CoreText
import SwiftUI
import UIKit

// Logs, from the first code of the app, what the fonts named in UIAppFonts can be used for.
let size: CGFloat = 20
let sample = "Hamburgefonstiv"
// In the order of UIAppFonts: a file in the root, one in a subdirectory, one the bundle does not
// hold and one that is in Fonts/ and named without it.
let names = ["LiberationSans", "LiberationSans-Bold", "BIZUDGothic-Bold", "BIZUDGothic-Regular"]
// A name no font has, for what SwiftUI shows without the font.
let unknown = "Nashi-NoSuchFont"

func log(_ text: String) {
    print("NASHI_LAUNCH: \(text)")
    fflush(nil)
}

func number(_ value: Double) -> String { String(format: "%.6f", value) }

@MainActor
func logFonts() {
    for name in names {
        if let font = UIFont(name: name, size: size) {
            let width = (sample as NSString).size(withAttributes: [.font: font]).width
            log("UIFont \(name): \(font.fontName), \(font.familyName), width \(number(Double(width)))")
        } else {
            log("UIFont \(name): nil")
        }
        let font = CTFontCreateWithName(name as CFString, size, nil)
        let postScript = CTFontCopyPostScriptName(font) as String
        if postScript == name {
            let key = NSAttributedString.Key(kCTFontAttributeName as String)
            let line = CTLineCreateWithAttributedString(NSAttributedString(string: sample, attributes: [key: font]))
            let width = CTLineGetTypographicBounds(line, nil, nil, nil)
            log("CTFont \(name): \(postScript), \(CTFontCopyFamilyName(font) as String), width \(number(width))")
        } else {
            log("CTFont \(name): another font")
        }
    }
    let url = Bundle.main.url(forResource: "LiberationSans-Regular", withExtension: "ttf")!
    log("registering the root file again: \(CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil))")
}

@MainActor
enum Widths {
    static var values: [String: CGFloat] = [:]

    static func record(_ name: String, _ width: CGFloat) {
        guard values.updateValue(width, forKey: name) == nil, values.count == names.count + 1 else { return }
        let plain = values[unknown]!
        for name in names {
            let width = values[name]!
            // What a name no font has shows is the system's choice, so a face that is there is not
            // compared with it: its width may be the same.
            if UIFont(name: name, size: size) == nil && width == plain {
                log("Font.custom \(name): as for a name no font has")
            } else {
                log("Font.custom \(name): width \(number(Double(width)))")
            }
        }
        print("NASHI_LAUNCH_ACTIVE")
        fflush(nil)
    }
}

@main
struct AppFontsApp: App {
    init() {
        logFonts()
    }

    var body: some Scene {
        WindowGroup {
            VStack {
                ForEach(names + [unknown], id: \.self) { name in
                    Text(verbatim: sample)
                        .font(.custom(name, fixedSize: size))
                        .background(GeometryReader { proxy in
                            Color.clear.onAppear { Widths.record(name, proxy.size.width) }
                        })
                }
            }
        }
    }
}
