// SPDX-License-Identifier: Apache-2.0

/// A publisher that plays a recorded series of elements and a completion back to each subscriber.
public struct Record<Output, Failure>: Publisher where Failure: Error {
    public let recording: Record<Output, Failure>.Recording

    public init(record: (inout Record<Output, Failure>.Recording) -> Void) {
        var recording = Record<Output, Failure>.Recording()
        record(&recording)
        self.recording = recording
    }

    public init(recording: Record<Output, Failure>.Recording) {
        self.recording = recording
    }

    public init(output: [Output], completion: Subscribers.Completion<Failure>) {
        self.recording = Record<Output, Failure>.Recording(output: output, completion: completion)
    }

    public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Output == S.Input {
        SequenceSubscription.attach(subscriber, to: recording.output, completion: recording.completion, name: "Record")
    }

    /// A recorded series of elements followed by a completion.
    public struct Recording {
        public typealias Input = Output

        private var recordedOutput: [Output]
        private var recordedCompletion: Subscribers.Completion<Failure>
        /// Whether a completion was added, or given to `init(output:completion:)`.
        private var isComplete: Bool

        public var output: [Output] {
            recordedOutput
        }

        public var completion: Subscribers.Completion<Failure> {
            recordedCompletion
        }

        public init() {
            recordedOutput = []
            recordedCompletion = .finished
            isComplete = false
        }

        public init(output: [Output], completion: Subscribers.Completion<Failure> = .finished) {
            recordedOutput = output
            recordedCompletion = completion
            isComplete = true
        }

        public mutating func receive(_ input: Record<Output, Failure>.Recording.Input) {
            precondition(!isComplete, "Record.Recording: an output cannot be added after the completion")
            recordedOutput.append(input)
        }

        public mutating func receive(completion: Subscribers.Completion<Failure>) {
            precondition(!isComplete, "Record.Recording: a completion can be added only once")
            recordedCompletion = completion
            isComplete = true
        }
    }
}

/// The keys of the encoded form, which the oracle recorded as `recording`.
private enum RecordCodingKeys: String, CodingKey {
    case recording
}

/// The keys of the encoded form, which the oracle recorded as `output` and `completion`.
private enum RecordingCodingKeys: String, CodingKey {
    case output
    case completion
}

extension Record: Codable where Output: Decodable, Output: Encodable, Failure: Decodable, Failure: Encodable {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: RecordCodingKeys.self)
        self.init(recording: try container.decode(Record<Output, Failure>.Recording.self, forKey: .recording))
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: RecordCodingKeys.self)
        try container.encode(recording, forKey: .recording)
    }
}

extension Record.Recording: Codable where Output: Decodable, Output: Encodable, Failure: Decodable, Failure: Encodable {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: RecordingCodingKeys.self)
        self.init(output: try container.decode([Output].self, forKey: .output), completion: try container.decode(Subscribers.Completion<Failure>.self, forKey: .completion))
    }

    public func encode(into encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: RecordingCodingKeys.self)
        try container.encode(recordedOutput, forKey: .output)
        try container.encode(recordedCompletion, forKey: .completion)
    }

    public func encode(to encoder: any Encoder) throws {
        try encode(into: encoder)
    }
}
