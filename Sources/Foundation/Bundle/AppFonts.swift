// SPDX-License-Identifier: Apache-2.0
// The files UIAppFonts names (docs/spec/UIKit/AppFonts.md). The font backend asks for them by the
// symbol name, since it is also built beside a Foundation that has no Bundle.

@usableFromInline
@_silgen_name("_NashiAppFontPaths")
internal func nashiAppFontPaths() -> [String] {
    let bundle = Bundle.main
    guard let entries = bundle.infoDictionary?["UIAppFonts"] as? [Any],
          let root = bundle.resourcePath else { return [] }
    return entries.compactMap { entry in
        guard let entry = entry as? String, !entry.utf8.contains(0),
              !entry.split(separator: "/").contains("..") else { return nil }
        return root + "/" + entry
    }
}
