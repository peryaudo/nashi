// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
internal import Synchronization
internal import NashiRuntime
internal import CNashiHarfBuzz

/// The vertical metrics iOS states for a font, in thousandths of its size.
struct StatedMetrics: Sendable {
    let ascender, descender, leading, capHeight, xHeight: CGFloat

    subscript(tag: hb_ot_metrics_tag_t) -> CGFloat? {
        switch tag {
        case HB_OT_METRICS_TAG_HORIZONTAL_ASCENDER: ascender
        case HB_OT_METRICS_TAG_HORIZONTAL_DESCENDER: descender
        case HB_OT_METRICS_TAG_HORIZONTAL_LINE_GAP: leading
        case HB_OT_METRICS_TAG_CAP_HEIGHT: capHeight
        case HB_OT_METRICS_TAG_X_HEIGHT: xHeight
        default: nil
        }
    }
}

// Fonts of iOS that Nashi does not carry, asked for by name and drawn with an OFL face of the same
// kind (docs/spec/SwiftUI/NamedSystemFonts.md). The face answers to iOS's names and has iOS's
// vertical metrics; its glyphs and widths are its own.
enum NamedSystemFonts {
    /// No font of iOS or of an app is named with a leading dot, so only SwiftUI's fallback asks for this.
    private static let unknownName = ".NashiUnknownFontName"

    private struct Entry: Sendable {
        let postScript, family, fullName: String
        let metrics: StatedMetrics
        /// The staged file and the variable that names another; nil draws with the system font's Latin face.
        let staged: (variable: String, file: String)?
    }

    private static let table = [
        // UIKit/SystemFont/named_round_gothic_metrics.
        Entry(postScript: "HiraMaruProN-W4", family: "Hiragino Maru Gothic ProN",
              fullName: "Hiragino Maru Gothic ProN W4",
              metrics: StatedMetrics(ascender: 880, descender: -120, leading: 500, capHeight: 771, xHeight: 547),
              staged: ("NASHI_NAMED_FONT_MARU_GOTHIC", "MPLUSRounded1c-Regular.ttf")),
        // UIKit/SystemFont/named_app_font_metrics.
        Entry(postScript: "HelveticaNeue", family: "Helvetica Neue", fullName: "Helvetica Neue",
              metrics: StatedMetrics(ascender: 952, descender: -213, leading: 28, capHeight: 714, xHeight: 517),
              staged: nil),
        // What SwiftUI draws for a name no font has: a line of 1.15 sizes (SwiftUI/SystemFont/unknown_face,
        // named_app_font_text_sizes). The ascender and the other metrics are Liberation Sans's own.
        Entry(postScript: unknownName, family: unknownName, fullName: unknownName,
              metrics: StatedMetrics(ascender: 905, descender: -245, leading: 0, capHeight: 688, xHeight: 519),
              staged: nil),
    ]

    private static let loaded = Mutex<[String: FontFace]>([:])

    // The PostScript, family and full names find the font, in any case of letters
    // (UIKit/SystemFont/named_font_name_lookup).
    static func face(named name: String) -> FontFace? {
        let key = name.lowercased()
        guard let entry = table.first(where: {
            [$0.postScript, $0.family, $0.fullName].contains { $0.lowercased() == key }
        }) else { return nil }
        return loaded.withLock { loaded in
            if let face = loaded[entry.postScript] { return face }
            let face = open(entry)
            face.standsFor(postScript: entry.postScript, family: entry.family, fullName: entry.fullName,
                           metrics: entry.metrics)
            loaded[entry.postScript] = face
            return face
        }
    }

    private static func open(_ entry: Entry) -> FontFace {
        // A second reading of the system font's file, whose names and metrics are then the entry's.
        let (variable, file) = entry.staged ?? ("", "")
        let (face, path) = entry.staged == nil
            ? (FontFace(path: SystemFontFaces.regular.path), SystemFontFaces.regular.path)
            : SystemFontFaces.load(variable, bundled: ".nashi-named-fonts/" + file)
        guard let face else { fatalError("\(variable) is absent and no readable font exists at \(path)") }
        return face
    }
}

extension FontFace {
    // Called before the face is shared.
    func standsFor(postScript: String, family: String, fullName: String, metrics: StatedMetrics) {
        (self.postScript, self.family, self.fullName) = (postScript, family, fullName)
        stated = metrics
    }

    /// A stated metric in the face's units; nil leaves the font file's.
    func statedMetric(_ tag: hb_ot_metrics_tag_t) -> CGFloat? {
        stated?[tag].map { $0 * CGFloat(units) / 1000 }
    }

    /// Whether the face stands in for a font of iOS, which falls back as the system font does.
    public var isStandIn: Bool { stated != nil }

    // The other entries of the name table are the substitute's, which are not iOS's.
    func standInName(_ id: UInt32) -> String {
        switch id {
        case 1: return family
        case 4: return fullName
        case 6: return postScript
        default: nashiUnimplemented("CTFontCopyName(_:_:)")
        }
    }
}
