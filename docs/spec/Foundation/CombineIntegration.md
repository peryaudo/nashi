<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/CombineIntegration

The api-docs area of the 243 entries of `api-docs/Foundation.json` that make Foundation's and
Dispatch's types work with Combine: `NotificationCenter.publisher(for:object:)` and
`NotificationCenter.Publisher`, `Timer.publish(every:tolerance:on:in:options:)` and
`Timer.TimerPublisher`, `RunLoop`, `OperationQueue` and `DispatchQueue` as schedulers with their
time, stride and option types, `NSObject.KeyValueObservingPublisher` with
`_KeyValueCodingAndObservingPublishing.publisher(for:options:)`, and the conformances of
`JSONEncoder`, `JSONDecoder`, `PropertyListEncoder` and `PropertyListDecoder` to Combine's
top-level coder protocols.

Its spec memo is `docs/spec/Combine/FoundationIntegration.md` (BACKLOG line
`Combine/FoundationIntegration`), which gives the sources, the reason these entries are listed in
`api-docs/Foundation.json` (and not in a Dispatch or Objective-C file, which Nashi does not have),
the documented behavior, what Apple's OSS reads, and the open items; the probes of the item are
under `Combine/FoundationIntegration`. The declarations are in
`Sources/Foundation/CombineIntegration/`.
