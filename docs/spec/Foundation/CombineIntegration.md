<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/CombineIntegration

Foundation declares the notification and timer publishers, the RunLoop and OperationQueue
schedulers, the key-value observing publisher, and the conformances of JSONEncoder,
JSONDecoder, PropertyListEncoder and PropertyListDecoder to Combine's top-level coder
protocols. Their entries are in `api-docs/Foundation.json` and their declarations are in
`Sources/Foundation/CombineIntegration/`.

See `docs/spec/Combine/FoundationIntegration.md` for the sources, the oracle results, and
the DispatchQueue scheduler entries declared in Combine. The probes are under
`Combine/FoundationIntegration`.

`URLSession.dataTaskPublisher(for:)` and `URLSession.DataTaskPublisher` are also entered with this
area and declared in `Sources/Foundation/CombineIntegration/DataTaskPublisher.swift`. Their sources,
specification and probes are in `docs/spec/Combine/URLSessionPublisher.md` and under
`Combine/URLSessionPublisher`.
