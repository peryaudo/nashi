<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/ImageSource

## Unspecified: confirm with a probe

- U1. UIKit import visibility. ADR-0255 leaves the question of ImageIO's
  re-export by UIKit open. The module-registration item (`harness/m6-modules`)
  has an empty `api-docs/ImageIO.json` inventory. As part of the ImageSource
  baseline, once its public declarations are inventoried, add a public compile
  probe that imports UIKit and ProbeKit, with no explicit ImageIO import, and
  references `CGImageSource.self` by its unqualified name. Compare its oracle
  build result with the ImageSource type's ordinary compile probe importing
  ImageIO explicitly. Successful compilation in both establishes that the
  unqualified name is visible through UIKit alone. If the UIKit-only probe is
  rejected while the explicit import builds, record the diagnostic here as the
  oracle observation and repair the rejected probe to use the explicit import.
  The target's re-export decision must follow that observation.

## Oracle results

Pending the ImageSource baseline. UIKit-only visibility has not been observed.

## Target implementation

`Sources/UIKit/UIKit.swift` will re-export ImageIO if U1 establishes that
visibility on the simulator.
`UIKitImportTests.testImportImageIOResolvesOnTarget` passed with the target
frameworks built by `make build`. It verifies the explicit import; the
UIKit-only visibility of a public ImageIO declaration awaits U1.
