// SPDX-License-Identifier: Apache-2.0

// The session as a value (docs/spec/AVFAudio/AVAudioSession.md). No sound device is opened: the
// route, the hardware values and what each setter accepts are those of the oracle's goldens.
@_exported import Foundation
internal import NashiRuntime

public typealias AVAudioInteger = Int
public typealias AudioChannelLabel = UInt32

@objc(AVAudioSession)
public class AVAudioSession: NSObject, @unchecked Sendable {
    private struct State {
        var category = Category.soloAmbient
        var mode = Mode.default
        var policy = RouteSharingPolicy.default
        var options: CategoryOptions = []
        // "Oracle findings": once set, the far-field bit reads in every later configuration.
        var hasBeenActive = false
        var farFieldBit: CategoryOptions = []
        var sampleRate = 48000.0
        var preferredSampleRate = 0.0
        var preferredIOBufferDuration = 0.02
        var bufferFrames = 480.0
        var preferredInputChannels = 1
        var preferredOutputChannels = 2
        var inputGain: Float = 1
        var hasPreferredInput = false
        var preferredInputOrientation = StereoOrientation.none
        var preferredInjectionMode = MicrophoneInjectionMode.none
        var haptics = false
        var multichannel = false
        var noSystemAlerts = false
        var routeDisconnect = false
        var echoCancellation = false
        var outputMuted = false
    }

    private static let shared = AVAudioSession(fresh: ())
    private let lock = NSLock()
    private var state = State()

    private init(fresh: Void) { super.init() }

    public class func sharedInstance() -> AVAudioSession { shared }

    private func read<T>(_ value: (State) -> T) -> T {
        lock.withLock { value(state) }
    }

    private func write(_ change: (inout State) -> Void) {
        lock.withLock { change(&state) }
    }

    private static var badParameter: NSError {
        NSError(domain: NSOSStatusErrorDomain, code: ErrorCode.badParam.rawValue)
    }

    // MARK: Configuration

    public var category: AVAudioSession.Category { read { $0.category } }
    public var mode: AVAudioSession.Mode { read { $0.mode } }
    public var categoryOptions: AVAudioSession.CategoryOptions { read { $0.options.union($0.farFieldBit) } }
    public var routeSharingPolicy: AVAudioSession.RouteSharingPolicy { read { $0.policy } }

    public var availableCategories: [AVAudioSession.Category] {
        [.ambient, .soloAmbient, .playback, .record, .playAndRecord, .multiRoute]
    }

    // gameChat can be set but is not listed.
    public var availableModes: [AVAudioSession.Mode] {
        [.default, .voiceChat, .videoRecording, .measurement, .moviePlayback, .videoChat, .shortFormVideo,
         .spokenAudio, .dualRoute, .voicePrompt]
    }

    public func setCategory(_ category: AVAudioSession.Category) throws {
        try configure(category, mode: nil, policy: .default, options: [], member: "AVAudioSession.setCategory(_:)")
    }

    public func setCategory(_ category: AVAudioSession.Category, options: AVAudioSession.CategoryOptions = []) throws {
        try configure(category, mode: nil, policy: .default, options: options, member: "AVAudioSession.setCategory(_:options:)")
    }

    public func setCategory(_ category: AVAudioSession.Category, mode: AVAudioSession.Mode, options: AVAudioSession.CategoryOptions = []) throws {
        try configure(category, mode: mode, policy: .default, options: options, member: "AVAudioSession.setCategory(_:mode:options:)")
    }

    public func setCategory(_ category: AVAudioSession.Category, mode: AVAudioSession.Mode, policy: AVAudioSession.RouteSharingPolicy, options: AVAudioSession.CategoryOptions = []) throws {
        try configure(category, mode: mode, policy: policy, options: options, member: "AVAudioSession.setCategory(_:mode:policy:options:)")
    }

    // A nil mode keeps the current one.
    private func configure(_ category: Category, mode: Mode?, policy: RouteSharingPolicy, options: CategoryOptions, member: String) throws {
        // "Ended the process".
        if policy == .independent {
            fatalError("RouteSharingPolicyException: the policy of \(member) is independent")
        }
        let known: CategoryOptions = [.mixWithOthers, .duckOthers, .allowBluetoothHFP, .defaultToSpeaker,
                                      .interruptSpokenAudioAndMixWithOthers, .allowBluetoothA2DP, .allowAirPlay,
                                      .overrideMutedMicrophoneInterruption, .farFieldInput, .bluetoothHighQualityRecording]
        guard known.isSuperset(of: options) else { nashiUnimplemented(member) }
        guard category != .audioProcessing else { nashiUnimplemented(member) }
        guard availableCategories.contains(category) else { throw Self.badParameter }
        if let mode, !isKnown(mode) { throw Self.badParameter }
        let longForm = policy == .longFormAudio || policy == .longFormVideo
        guard longForm || policy == .default else { nashiUnimplemented(member) }
        if longForm {
            let newMode = mode ?? read { $0.mode }
            guard category == .playback, Self.longFormModes.contains(newMode), options.isEmpty else { throw Self.badParameter }
        }
        // A far-field input is refused; which categories take the rest of the request first is per option set.
        let farField = options.contains(.farFieldInput)
        if farField {
            let applying: [Category]
            switch options {
            case [.farFieldInput]: applying = [.ambient, .soloAmbient, .playback, .playAndRecord]
            case [.farFieldInput, .allowBluetoothHFP]: applying = [.playAndRecord, .multiRoute]
            default: nashiUnimplemented(member)
            }
            guard applying.contains(category) else { throw Self.badParameter }
        }
        var stored = options.subtracting([.farFieldInput, .bluetoothHighQualityRecording])
        if stored.contains(.duckOthers) { stored.insert(.mixWithOthers) }
        write {
            $0.category = category
            $0.mode = mode ?? $0.mode
            $0.policy = policy
            $0.options = stored
            if longForm {
                $0.farFieldBit = []
            } else if $0.hasBeenActive && (!options.isEmpty || (mode != nil && mode != .default)) {
                $0.farFieldBit = .farFieldInput
            }
        }
        if farField { throw Self.badParameter }
    }

    private static let longFormModes: [Mode] = [.default, .moviePlayback, .spokenAudio]

    private func isKnown(_ mode: Mode) -> Bool {
        mode == .gameChat || availableModes.contains(mode)
    }

    public func setMode(_ mode: AVAudioSession.Mode) throws {
        guard isKnown(mode) else { throw Self.badParameter }
        write {
            $0.mode = mode
            if $0.hasBeenActive && $0.policy == .default && mode != .default { $0.farFieldBit = .farFieldInput }
        }
    }

    // MARK: Activation

    // Without another app or a sound device every activation and deactivation succeeds.
    public func setActive(_ active: Bool, options: AVAudioSession.SetActiveOptions = []) throws {
        if active { write { $0.hasBeenActive = true } }
    }

    // The speaker is already the only output, so the route stays.
    public func overrideOutputAudioPort(_ portOverride: AVAudioSession.PortOverride) throws {
        guard portOverride == .none || portOverride == .speaker else {
            nashiUnimplemented("AVAudioSession.overrideOutputAudioPort(_:)")
        }
        if portOverride == .speaker {
            write { if $0.hasBeenActive { $0.farFieldBit = .farFieldInput } }
        }
    }

    // MARK: Route

    @objc public dynamic var currentRoute: AVAudioSessionRouteDescription {
        let category = read { $0.category }
        let records = category == .record || category == .playAndRecord || category == .multiRoute
        return AVAudioSessionRouteDescription(inputs: records ? [.microphone()] : [],
                                              outputs: category == .record ? [] : [.speaker()])
    }

    public var availableInputs: [AVAudioSessionPortDescription]? { [.microphone()] }
    public var isInputAvailable: Bool { true }

    public var preferredInput: AVAudioSessionPortDescription? {
        read { $0.hasPreferredInput } ? .microphone() : nil
    }

    public func setPreferredInput(_ inPort: AVAudioSessionPortDescription?) throws {
        if let inPort, inPort != .microphone() { nashiUnimplemented("AVAudioSession.setPreferredInput(_:)") }
        write { $0.hasPreferredInput = inPort != nil }
    }

    public var inputDataSource: AVAudioSessionDataSourceDescription? { nil }
    public var inputDataSources: [AVAudioSessionDataSourceDescription]? { nil }
    public var outputDataSource: AVAudioSessionDataSourceDescription? { nil }
    public var outputDataSources: [AVAudioSessionDataSourceDescription]? { nil }

    // No port has data sources to choose from.
    public func setInputDataSource(_ dataSource: AVAudioSessionDataSourceDescription?) throws {
        throw Self.badParameter
    }

    public func setOutputDataSource(_ dataSource: AVAudioSessionDataSourceDescription?) throws {
        throw Self.badParameter
    }

    // MARK: Hardware values

    @objc public dynamic var outputVolume: Float { 0.6 }
    public var sampleRate: Double { read { $0.sampleRate } }
    public var inputLatency: TimeInterval { 0.0001 }
    public var outputLatency: TimeInterval { 0.0001 }
    public var inputNumberOfChannels: Int { 1 }
    public var outputNumberOfChannels: Int { 2 }
    public var maximumInputNumberOfChannels: Int { 2 }
    public var maximumOutputNumberOfChannels: Int { 2 }
    public var inputGain: Float { read { $0.inputGain } }
    public var isInputGainSettable: Bool { false }
    public var isOtherAudioPlaying: Bool { false }
    public var secondaryAudioShouldBeSilencedHint: Bool { false }
    public var renderingMode: AVAudioSession.RenderingMode { .notApplicable }
    public var supportedOutputChannelLayouts: [AVAudioChannelLayout] { [] }
    public var inputOrientation: AVAudioSession.StereoOrientation { .none }
    public var isEchoCancelledInputAvailable: Bool { false }
    public var isEchoCancelledInputEnabled: Bool { false }
    public var isMicrophoneInjectionAvailable: Bool { false }
    public var promptStyle: AVAudioSession.PromptStyle { .normal }

    public var ioBufferDuration: TimeInterval { read { $0.bufferFrames / $0.sampleRate } }

    // MARK: Preferences

    public var preferredSampleRate: Double { read { $0.preferredSampleRate } }
    public var preferredIOBufferDuration: TimeInterval { read { $0.preferredIOBufferDuration } }
    public var preferredInputNumberOfChannels: Int { read { $0.preferredInputChannels } }
    public var preferredOutputNumberOfChannels: Int { read { $0.preferredOutputChannels } }
    public var preferredInputOrientation: AVAudioSession.StereoOrientation { read { $0.preferredInputOrientation } }
    public var preferredMicrophoneInjectionMode: AVAudioSession.MicrophoneInjectionMode { read { $0.preferredInjectionMode } }
    public var allowHapticsAndSystemSoundsDuringRecording: Bool { read { $0.haptics } }
    public var supportsMultichannelContent: Bool { read { $0.multichannel } }
    public var prefersNoInterruptionsFromSystemAlerts: Bool { read { $0.noSystemAlerts } }
    public var prefersInterruptionOnRouteDisconnect: Bool { read { $0.routeDisconnect } }
    public var prefersEchoCancelledInput: Bool { read { $0.echoCancellation } }
    public var isOutputMuted: Bool { read { $0.outputMuted } }

    // The rates a golden shows granted, ascending: a request gets the last one it reaches.
    private static let grantedRates: [Double] = [8000, 11025, 22050, 32000, 44100, 48000, 96000]

    public func setPreferredSampleRate(_ sampleRate: Double) throws {
        guard sampleRate.isFinite else { nashiUnimplemented("AVAudioSession.setPreferredSampleRate(_:)") }
        write {
            $0.preferredSampleRate = sampleRate
            $0.sampleRate = Self.grantedRates.last { $0 <= sampleRate } ?? Self.grantedRates[0]
        }
    }

    public func setPreferredIOBufferDuration(_ duration: TimeInterval) throws {
        guard duration.isFinite else { nashiUnimplemented("AVAudioSession.setPreferredIOBufferDuration(_:)") }
        write {
            $0.preferredIOBufferDuration = duration
            // A whole power of two of frames from 32 to 4096, which a later sample rate keeps.
            let frames = min(max(duration * $0.sampleRate, 32), 4096)
            $0.bufferFrames = Double(sign: .plus, exponent: frames.exponent, significand: 1)
        }
    }

    public func setPreferredInputNumberOfChannels(_ count: Int) throws {
        guard Int32(exactly: count) != nil else {
            nashiUnimplemented("AVAudioSession.setPreferredInputNumberOfChannels(_:)")
        }
        write { $0.preferredInputChannels = count }
    }

    // The output count reads back as an unsigned 32-bit number.
    public func setPreferredOutputNumberOfChannels(_ count: Int) throws {
        guard let narrow = Int32(exactly: count) else {
            nashiUnimplemented("AVAudioSession.setPreferredOutputNumberOfChannels(_:)")
        }
        write { $0.preferredOutputChannels = Int(UInt32(bitPattern: narrow)) }
    }

    // Any finite gain is kept, though the gain cannot be set on this route.
    public func setInputGain(_ gain: Float) throws {
        guard gain.isFinite else { nashiUnimplemented("AVAudioSession.setInputGain(_:)") }
        write { $0.inputGain = gain }
    }

    public func setPreferredInputOrientation(_ orientation: AVAudioSession.StereoOrientation) throws {
        guard (0...4).contains(orientation.rawValue) else {
            nashiUnimplemented("AVAudioSession.setPreferredInputOrientation(_:)")
        }
        write { $0.preferredInputOrientation = orientation }
    }

    public func setPreferredMicrophoneInjectionMode(_ inValue: AVAudioSession.MicrophoneInjectionMode) throws {
        guard inValue == .none || inValue == .spokenAudio else {
            nashiUnimplemented("AVAudioSession.setPreferredMicrophoneInjectionMode(_:)")
        }
        write { $0.preferredInjectionMode = inValue }
    }

    // No audio unit reads the preference, and no property reports it.
    public func setAggregatedIOPreference(_ inIOType: AVAudioSession.IOType) throws {
        guard inIOType == .notSpecified || inIOType == .aggregated else {
            nashiUnimplemented("AVAudioSession.setAggregatedIOPreference(_:)")
        }
    }

    public func setAllowHapticsAndSystemSoundsDuringRecording(_ inValue: Bool) throws {
        write { $0.haptics = inValue }
    }

    public func setSupportsMultichannelContent(_ inValue: Bool) throws {
        write { $0.multichannel = inValue }
    }

    public func setPrefersNoInterruptionsFromSystemAlerts(_ inValue: Bool) throws {
        write { $0.noSystemAlerts = inValue }
    }

    public func setPrefersInterruptionOnRouteDisconnect(_ inValue: Bool) throws {
        write { $0.routeDisconnect = inValue }
    }

    public func setPrefersEchoCancelledInput(_ value: Bool) throws {
        write { $0.echoCancellation = value }
    }

    public func setOutputMuted(_ muted: Bool) throws {
        write { $0.outputMuted = muted }
    }

    // MARK: Permission and route selection

    // Nothing asks the person, so the answer stays open.
    public var recordPermission: AVAudioSession.RecordPermission { .undetermined }

    public func requestRecordPermission(_ response: @escaping (Bool) -> Void) {
        nashiUnimplemented("AVAudioSession.requestRecordPermission(_:)")
    }

    public func prepareRouteSelectionForPlayback() async -> (Bool, AVAudioSession.RouteSelection) {
        nashiUnimplemented("AVAudioSession.prepareRouteSelectionForPlayback()")
    }

    public func prepareRouteSelectionForPlayback(completionHandler: @escaping @Sendable (Bool, AVAudioSession.RouteSelection) -> Void) {
        nashiUnimplemented("AVAudioSession.prepareRouteSelectionForPlayback(completionHandler:)")
    }
}

@objc(AVAudioSessionCapability)
public class AVAudioSessionCapability: NSObject, @unchecked Sendable {
    private init(fresh: Void) { super.init() }

    public var isEnabled: Bool {
        nashiUnimplemented("AVAudioSessionCapability.isEnabled")
    }

    public var isSupported: Bool {
        nashiUnimplemented("AVAudioSessionCapability.isSupported")
    }
}

@objc(AVAudioSessionChannelDescription)
public class AVAudioSessionChannelDescription: NSObject, @unchecked Sendable {
    private init(fresh: Void) { super.init() }

    public var channelLabel: AudioChannelLabel {
        nashiUnimplemented("AVAudioSessionChannelDescription.channelLabel")
    }

    public var channelName: String {
        nashiUnimplemented("AVAudioSessionChannelDescription.channelName")
    }

    public var channelNumber: Int {
        nashiUnimplemented("AVAudioSessionChannelDescription.channelNumber")
    }

    public var owningPortUID: String {
        nashiUnimplemented("AVAudioSessionChannelDescription.owningPortUID")
    }
}

@objc(AVAudioSessionDataSourceDescription)
public class AVAudioSessionDataSourceDescription: NSObject, @unchecked Sendable {
    private init(fresh: Void) { super.init() }

    public var dataSourceID: NSNumber {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.dataSourceID")
    }

    public var dataSourceName: String {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.dataSourceName")
    }

    public var location: AVAudioSession.Location? {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.location")
    }

    public var orientation: AVAudioSession.Orientation? {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.orientation")
    }

    public var preferredPolarPattern: AVAudioSession.PolarPattern? {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.preferredPolarPattern")
    }

    public var selectedPolarPattern: AVAudioSession.PolarPattern? {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.selectedPolarPattern")
    }

    public var supportedPolarPatterns: [AVAudioSession.PolarPattern]? {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.supportedPolarPatterns")
    }

    public func setPreferredPolarPattern(_ pattern: AVAudioSession.PolarPattern?) throws {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.setPreferredPolarPattern(_:)")
    }
}

@objc(AVAudioSessionPortDescription)
public class AVAudioSessionPortDescription: NSObject, @unchecked Sendable {
    public let portType: AVAudioSession.Port

    private init(_ portType: AVAudioSession.Port) {
        self.portType = portType
        super.init()
    }

    // The built-in ports are named after their types.
    fileprivate static func microphone() -> AVAudioSessionPortDescription { .init(.builtInMic) }
    fileprivate static func speaker() -> AVAudioSessionPortDescription { .init(.builtInSpeaker) }

    public var portName: String { portType.rawValue }
    public var uid: String { portType.rawValue }
    public var channels: [AVAudioSessionChannelDescription]? { nil }
    public var dataSources: [AVAudioSessionDataSourceDescription]? { nil }
    public var preferredDataSource: AVAudioSessionDataSourceDescription? { nil }
    public var selectedDataSource: AVAudioSessionDataSourceDescription? { nil }
    public var hasHardwareVoiceCallProcessing: Bool { false }
    public var isSpatialAudioEnabled: Bool { false }
    public var bluetoothMicrophoneExtension: AVAudioSessionPortExtensionBluetoothMicrophone? { nil }

    public func setPreferredDataSource(_ dataSource: AVAudioSessionDataSourceDescription?) throws {
        throw NSError(domain: NSOSStatusErrorDomain, code: AVAudioSession.ErrorCode.badParam.rawValue)
    }

    public override func isEqual(_ object: Any?) -> Bool {
        (object as? AVAudioSessionPortDescription)?.portType == portType
    }

    public override var hash: Int { portType.hashValue }
}

@objc(AVAudioSessionPortExtensionBluetoothMicrophone)
public class AVAudioSessionPortExtensionBluetoothMicrophone: NSObject, @unchecked Sendable {
    private init(fresh: Void) { super.init() }

    public var farFieldCapture: AVAudioSessionCapability {
        nashiUnimplemented("AVAudioSessionPortExtensionBluetoothMicrophone.farFieldCapture")
    }

    public var highQualityRecording: AVAudioSessionCapability {
        nashiUnimplemented("AVAudioSessionPortExtensionBluetoothMicrophone.highQualityRecording")
    }
}

@objc(AVAudioSessionRouteDescription)
public class AVAudioSessionRouteDescription: NSObject, @unchecked Sendable {
    public let inputs: [AVAudioSessionPortDescription]
    public let outputs: [AVAudioSessionPortDescription]

    fileprivate init(inputs: [AVAudioSessionPortDescription], outputs: [AVAudioSessionPortDescription]) {
        self.inputs = inputs
        self.outputs = outputs
        super.init()
    }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? AVAudioSessionRouteDescription else { return false }
        return other.inputs == inputs && other.outputs == outputs
    }

    public override var hash: Int {
        var hasher = Hasher()
        hasher.combine(inputs)
        hasher.combine(outputs)
        return hasher.finalize()
    }
}
