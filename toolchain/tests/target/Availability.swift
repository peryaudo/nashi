// SPDX-License-Identifier: Apache-2.0
// Declarations with iOS availability and uses of them, for toolchain/tests/test_target.py. The
// comments state every diagnostic an iOS target gives for this file, in the form the frontend
// checks with -verify: `expected-` those at every deployment version from 17.0 to 26.2,
// `expected-v17-` those at 17.0 only, `expected-ext-` those under -application-extension only.
// The Nashi target must give the same. Nothing here needs a standard library (-parse-stdlib).

@available(iOS, unavailable)
func unavailableOnIOS() {} // expected-note 2 {{'unavailableOnIOS()' has been explicitly marked unavailable here}}

@available(iOS, unavailable, message: "not on a phone")
func unavailableOnIOSWithMessage() {} // expected-note {{'unavailableOnIOSWithMessage()' has been explicitly marked unavailable here}}

@available(iOS 99, *)
func introducedInIOS99() {}

@available(iOS 26.2, *)
func introducedInIOS26_2() {}

@available(iOS 26.3, *)
func introducedInIOS26_3() {}

@available(iOS 17.0, *)
func introducedInIOS17() {}

@available(iOS 17.1, *)
func introducedInIOS17_1() {}

@available(iOS, introduced: 8.0, deprecated: 13.0, message: "use something newer")
func deprecatedInIOS13() {}

@available(iOS, introduced: 8.0, deprecated: 99.0)
func deprecatedInIOS99() {}

@available(iOS, introduced: 8.0, obsoleted: 13.0)
func obsoletedInIOS13() {} // expected-note {{'obsoletedInIOS13()' was obsoleted in iOS 13.0}}

@available(iOS, introduced: 8.0, obsoleted: 99.0)
func obsoletedInIOS99() {}

@available(macOS, unavailable)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
@available(macCatalyst, unavailable)
func unavailableOnEveryOtherPlatform() {}

@available(macOS 99, tvOS 99, watchOS 99, visionOS 99, macCatalyst 99, *)
func introducedIn99OnEveryOtherPlatform() {}

@available(iOSApplicationExtension, unavailable)
func unavailableInIOSExtensions() {} // expected-ext-note {{'unavailableInIOSExtensions()' has been explicitly marked unavailable here}}

func unguardedUses() { // expected-note 2 {{add '@available' attribute to enclosing global function}} expected-v17-note 2 {{add '@available' attribute to enclosing global function}}
  unavailableOnIOS() // expected-error {{'unavailableOnIOS()' is unavailable in iOS}}
  unavailableOnIOSWithMessage() // expected-error {{'unavailableOnIOSWithMessage()' is unavailable in iOS: not on a phone}}
  introducedInIOS99() // expected-error {{'introducedInIOS99()' is only available in iOS 99 or newer}} expected-note {{add 'if #available' version check}}
  introducedInIOS26_2() // expected-v17-error {{'introducedInIOS26_2()' is only available in iOS 26.2 or newer}} expected-v17-note {{add 'if #available' version check}}
  introducedInIOS26_3() // expected-error {{'introducedInIOS26_3()' is only available in iOS 26.3 or newer}} expected-note {{add 'if #available' version check}}
  introducedInIOS17()
  introducedInIOS17_1() // expected-v17-error {{'introducedInIOS17_1()' is only available in iOS 17.1 or newer}} expected-v17-note {{add 'if #available' version check}}
  deprecatedInIOS13() // expected-warning {{'deprecatedInIOS13()' was deprecated in iOS 13.0: use something newer}}
  deprecatedInIOS99()
  obsoletedInIOS13() // expected-error {{'obsoletedInIOS13()' is unavailable in iOS}}
  obsoletedInIOS99()
  unavailableOnEveryOtherPlatform()
  introducedIn99OnEveryOtherPlatform()
  unavailableInIOSExtensions() // expected-ext-error {{'unavailableInIOSExtensions()' is unavailable in application extensions for iOS}}
}

func guardedUses() { // expected-note 4 {{add '@available' attribute to enclosing global function}}
  if #available(iOS 99, *) {
    introducedInIOS99()
    introducedInIOS26_3()
  } else {
    introducedInIOS99() // expected-error {{'introducedInIOS99()' is only available in iOS 99 or newer}} expected-note {{add 'if #available' version check}}
  }
  if #available(iOS 26.3, *) {
    introducedInIOS26_3()
    introducedInIOS99() // expected-error {{'introducedInIOS99()' is only available in iOS 99 or newer}} expected-note {{add 'if #available' version check}}
  }
  if #available(macOS 99, *) {
    introducedInIOS99() // expected-error {{'introducedInIOS99()' is only available in iOS 99 or newer}} expected-note {{add 'if #available' version check}}
  }
  if #unavailable(iOS 99) {
    introducedInIOS99() // expected-error {{'introducedInIOS99()' is only available in iOS 99 or newer}} expected-note {{add 'if #available' version check}}
  } else {
    introducedInIOS99()
  }
  guard #available(iOS 99, *) else { return }
  introducedInIOS99()
}

@available(iOS 99, *)
func usesFromADeclarationIntroducedInIOS99() {
  introducedInIOS99()
  unavailableOnIOS() // expected-error {{'unavailableOnIOS()' is unavailable in iOS}}
}

@available(iOS, unavailable)
func usesFromADeclarationUnavailableOnIOS() {
  unavailableOnIOS()
}

@available(anyAppleOS 99, *)
func introducedInAnyAppleOS99() {}

@available(anyAppleOS, unavailable)
func unavailableOnAnyAppleOS() {} // expected-note {{'unavailableOnAnyAppleOS()' has been explicitly marked unavailable here}}

func usesOfAnyAppleOS() { // expected-note {{add '@available' attribute to enclosing global function}}
  introducedInAnyAppleOS99() // expected-error {{'introducedInAnyAppleOS99()' is only available in iOS 99 or newer}} expected-note {{add 'if #available' version check}}
  unavailableOnAnyAppleOS() // expected-error {{'unavailableOnAnyAppleOS()' is unavailable in iOS}}
  if #available(anyAppleOS 99, *) {
    introducedInAnyAppleOS99()
    introducedInIOS99()
  }
}
