// SPDX-License-Identifier: Apache-2.0
// The two type aliases Foundation declares for Combine's types (docs/spec/Foundation/CombineAliases.md).
// Foundation's build has to see the module Combine (Sources/Combine, which imports no Foundation).
import Combine

public typealias Published = Combine.Published

public typealias ObservableObject = Combine.ObservableObject
