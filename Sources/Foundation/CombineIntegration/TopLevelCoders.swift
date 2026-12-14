// SPDX-License-Identifier: Apache-2.0
// The coders of Foundation as Combine's top-level coders (docs/spec/Combine/FoundationIntegration.md, C1 to C6).
// Each conformance is met by the coder's own encode(_:) or decode(_:from:), whose input or output is Data.
import Combine
import FoundationEssentials

@available(iOS 13.0, *)
extension JSONEncoder: TopLevelEncoder {}

@available(iOS 13.0, *)
extension JSONDecoder: TopLevelDecoder {}

@available(iOS 13.0, *)
extension PropertyListEncoder: TopLevelEncoder {}

@available(iOS 13.0, *)
extension PropertyListDecoder: TopLevelDecoder {}
