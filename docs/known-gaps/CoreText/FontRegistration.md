<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/FontRegistration

Font manager API that this area leaves out. None of it has an entry or a declaration. Read from
https://developer.apple.com/documentation/coretext/core-text-functions and
https://developer.apple.com/documentation/coretext/core-text-constants on 2026-12-23.

All public probes of the area pass.

## Inputs that trap

No golden or page read decides these, so they reach `nashiUnimplemented`:

- a scope of a raw value above 3, in all four registration calls;
- an element of `fontURLs` that is not a URL.

## Needs CGFont

`CGFont` is not declared (see [CGContext](../CoreGraphics/CGContext.md)).

- `CTFontManagerRegisterGraphicsFont`
  (https://developer.apple.com/documentation/coretext/ctfontmanagerregistergraphicsfont(_:_:)), deprecated in
  iOS 18: registers a font held in memory and fails for one whose PostScript name is registered.
- `CTFontManagerUnregisterGraphicsFont`
  (https://developer.apple.com/documentation/coretext/ctfontmanagerunregistergraphicsfont(_:_:)), deprecated in
  iOS 18.

## For a later item

- `CTFontManagerRegisterFontsForURLs`, `CTFontManagerUnregisterFontsForURLs`.
- `CTFontManagerCopyAvailableFontURLs`, `CTFontManagerGetScopeForURL`, `CTFontManagerCompareFontFamilyNames`,
  `CTFontManagerIsSupportedFont`.
- Descriptors: `CTFontManagerRegisterFontDescriptors`, `CTFontManagerUnregisterFontDescriptors`,
  `CTFontManagerCopyRegisteredFontDescriptors`, `CTFontManagerEnableFontDescriptors`,
  `CTFontManagerCreateFontDescriptorsFromURL`, `CTFontManagerCreateFontDescriptorFromData`,
  `CTFontManagerCreateFontDescriptorsFromData`, `kCTFontManagerErrorFontDescriptorsKey`.
- Assets and other processes: `CTFontManagerRegisterFontsWithAssetNames`, `CTFontManagerRequestFonts`,
  `kCTFontManagerErrorFontAssetNameKey`.
- Change notice and auto-activation: `kCTFontManagerRegisteredFontsChangedNotification`,
  `kCTFontManagerBundleIdentifier`, `CTFontManagerCreateFontRequestRunLoopSource`,
  `CTFontManagerGetAutoActivationSetting`, `CTFontManagerSetAutoActivationSetting`,
  `CTFontManagerAutoActivationSetting`.
