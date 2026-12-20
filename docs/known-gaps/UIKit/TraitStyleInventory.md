<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/TraitStyleInventory

The baseline Linux judge (`make conform FILTER=UIKit/TraitStyleInventory`)
reported 0/10 PASS (10 FAIL). The area is outside `conformance/TARGET_AREAS.txt`,
so the official Linux toolchain builds the probes. Every failure reports
`build_error` with `error: no such module 'UIKit'`.

| Probe | Judge result | Waits for |
|---|---|---|
| compile_UITraitCollection_init_userInterfaceStyle | FAIL (build_error) | UIKit/SystemColorsOnTarget |
| compile_UITraitCollection_userInterfaceStyle | FAIL (build_error) | UIKit/SystemColorsOnTarget |
| compile_UIUserInterfaceStyle_dark | FAIL (build_error) | UIKit/SystemColorsOnTarget |
| compile_UIUserInterfaceStyle_init_colorScheme | FAIL (build_error) | UIKit/SystemColorsOnTarget and SwiftUI's ColorScheme |
| compile_UIUserInterfaceStyle_init_rawValue | FAIL (build_error) | UIKit/SystemColorsOnTarget |
| compile_UIUserInterfaceStyle_light | FAIL (build_error) | UIKit/SystemColorsOnTarget |
| compile_UIUserInterfaceStyle_rawValue | FAIL (build_error) | UIKit/SystemColorsOnTarget |
| compile_UIUserInterfaceStyle_unspecified | FAIL (build_error) | UIKit/SystemColorsOnTarget |
| compile_conformances_UIUserInterfaceStyle | FAIL (build_error) | UIKit/SystemColorsOnTarget |
| compile_type_UIUserInterfaceStyle | FAIL (build_error) | UIKit/SystemColorsOnTarget |
