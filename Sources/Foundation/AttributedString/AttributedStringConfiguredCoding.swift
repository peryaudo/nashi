// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials
internal import NashiRuntime

extension AttributedString: @retroactive EncodableWithConfiguration, @retroactive DecodableWithConfiguration {
    public func encode(to encoder: Encoder, configuration: AttributeScopeCodableConfiguration) throws {
        nashiUnimplemented("AttributedString.encode(to:configuration:)")
    }

    public init(from decoder: Decoder, configuration: AttributeScopeCodableConfiguration) throws {
        nashiUnimplemented("AttributedString.init(from:configuration:)")
    }
}

extension AttributeContainer: @retroactive EncodableWithConfiguration, @retroactive DecodableWithConfiguration {
    public func encode(to encoder: Encoder, configuration: AttributeScopeCodableConfiguration) throws {
        nashiUnimplemented("AttributeContainer.encode(to:configuration:)")
    }

    public init(from decoder: Decoder, configuration: AttributeScopeCodableConfiguration) throws {
        nashiUnimplemented("AttributeContainer.init(from:configuration:)")
    }
}
