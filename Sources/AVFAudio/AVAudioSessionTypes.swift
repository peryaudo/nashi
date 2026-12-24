// SPDX-License-Identifier: Apache-2.0

// The values the session takes and answers, each recorded (docs/spec/AVFAudio/AVAudioSession.md).
// The enumerations are imported C enumerations: any raw value makes one.
import Foundation

extension AVAudioSession {
    @frozen public struct ErrorCode: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        public let rawValue: AVAudioInteger
        public init?(rawValue: AVAudioInteger) { self.rawValue = rawValue }
        private init(_ rawValue: AVAudioInteger) { self.rawValue = rawValue }

        public static let badParam = Self(-50)
        public static let cannotInterruptOthers = Self(560557684)
        public static let cannotStartPlaying = Self(561015905)
        public static let cannotStartRecording = Self(561145187)
        public static let expiredSession = Self(561210739)
        public static let incompatibleCategory = Self(560161140)
        public static let insufficientPriority = Self(561017449)
        public static let isBusy = Self(560030580)
        public static let mediaServicesFailed = Self(1836282486)
        public static let missingEntitlement = Self(1701737535)
        public static let none = Self(0)
        public static let resourceNotAvailable = Self(561145203)
        public static let sessionNotActive = Self(1768841571)
        public static let siriIsRecording = Self(1936290409)
        public static let unspecified = Self(2003329396)
    }
}

extension AVAudioSession {
    @frozen public struct IOType: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }
        private init(_ rawValue: UInt) { self.rawValue = rawValue }

        public static let notSpecified = Self(0)
        public static let aggregated = Self(1)
    }
}

extension AVAudioSession {
    @frozen public struct InterruptionReason: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }
        private init(_ rawValue: UInt) { self.rawValue = rawValue }

        public static let `default` = Self(0)
        public static let appWasSuspended = Self(1)
        public static let builtInMicMuted = Self(2)
        public static let routeDisconnected = Self(4)
    }
}

extension AVAudioSession {
    @frozen public struct InterruptionType: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }
        private init(_ rawValue: UInt) { self.rawValue = rawValue }

        public static let ended = Self(0)
        public static let began = Self(1)
    }
}

extension AVAudioSession {
    @frozen public struct MicrophoneInjectionMode: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        private init(_ rawValue: Int) { self.rawValue = rawValue }

        public static let none = Self(0)
        public static let spokenAudio = Self(1)
    }
}

extension AVAudioSession {
    @frozen public struct PortOverride: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }
        private init(_ rawValue: UInt) { self.rawValue = rawValue }

        public static let none = Self(0)
        public static let speaker = Self(1936747378)
    }
}

extension AVAudioSession {
    @frozen public struct PromptStyle: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }
        private init(_ rawValue: UInt) { self.rawValue = rawValue }

        public static let none = Self(1852796517)
        public static let short = Self(1936224884)
        public static let normal = Self(1852992876)
    }
}

extension AVAudioSession {
    @frozen public struct RecordPermission: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }
        private init(_ rawValue: UInt) { self.rawValue = rawValue }

        public static let undetermined = Self(1970168948)
        public static let denied = Self(1684369017)
        public static let granted = Self(1735552628)
    }
}

extension AVAudioSession {
    @frozen public struct RenderingMode: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        private init(_ rawValue: Int) { self.rawValue = rawValue }

        public static let notApplicable = Self(0)
        public static let monoStereo = Self(1)
        public static let surround = Self(2)
        public static let spatialAudio = Self(3)
        public static let dolbyAudio = Self(4)
        public static let dolbyAtmos = Self(5)
    }
}

extension AVAudioSession {
    @frozen public struct RouteChangeReason: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }
        private init(_ rawValue: UInt) { self.rawValue = rawValue }

        public static let unknown = Self(0)
        public static let newDeviceAvailable = Self(1)
        public static let oldDeviceUnavailable = Self(2)
        public static let categoryChange = Self(3)
        public static let override = Self(4)
        public static let wakeFromSleep = Self(6)
        public static let noSuitableRouteForCategory = Self(7)
        public static let routeConfigurationChange = Self(8)
    }
}

extension AVAudioSession {
    @frozen public struct RouteSelection: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        private init(_ rawValue: Int) { self.rawValue = rawValue }

        public static let none = Self(0)
        public static let local = Self(1)
        public static let external = Self(2)
    }
}

extension AVAudioSession {
    @frozen public struct RouteSharingPolicy: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }
        private init(_ rawValue: UInt) { self.rawValue = rawValue }

        public static let `default` = Self(0)
        public static let longFormAudio = Self(1)
        public static let independent = Self(2)
        public static let longFormVideo = Self(3)
        public static let longForm = Self(1)
    }
}

extension AVAudioSession {
    @frozen public struct SilenceSecondaryAudioHintType: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }
        private init(_ rawValue: UInt) { self.rawValue = rawValue }

        public static let end = Self(0)
        public static let begin = Self(1)
    }
}

extension AVAudioSession {
    @frozen public struct StereoOrientation: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        private init(_ rawValue: Int) { self.rawValue = rawValue }

        public static let none = Self(0)
        public static let portrait = Self(1)
        public static let portraitUpsideDown = Self(2)
        public static let landscapeRight = Self(3)
        public static let landscapeLeft = Self(4)
    }
}

extension AVAudioSession {
    public struct Category: RawRepresentable, Hashable, Sendable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }

        public static let ambient = Self(rawValue: "AVAudioSessionCategoryAmbient")
        public static let audioProcessing = Self(rawValue: "AVAudioSessionCategoryAudioProcessing")
        public static let multiRoute = Self(rawValue: "AVAudioSessionCategoryMultiRoute")
        public static let playAndRecord = Self(rawValue: "AVAudioSessionCategoryPlayAndRecord")
        public static let playback = Self(rawValue: "AVAudioSessionCategoryPlayback")
        public static let record = Self(rawValue: "AVAudioSessionCategoryRecord")
        public static let soloAmbient = Self(rawValue: "AVAudioSessionCategorySoloAmbient")
    }
}

extension AVAudioSession {
    public struct Mode: RawRepresentable, Hashable, Sendable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }

        public static let `default` = Self(rawValue: "AVAudioSessionModeDefault")
        public static let dualRoute = Self(rawValue: "AVAudioSessionModeDualRoute")
        public static let gameChat = Self(rawValue: "AVAudioSessionModeGameChat")
        public static let measurement = Self(rawValue: "AVAudioSessionModeMeasurement")
        public static let moviePlayback = Self(rawValue: "AVAudioSessionModeMoviePlayback")
        public static let shortFormVideo = Self(rawValue: "AVAudioSessionModeShortFormVideo")
        public static let spokenAudio = Self(rawValue: "AVAudioSessionModeSpokenAudio")
        public static let videoChat = Self(rawValue: "AVAudioSessionModeVideoChat")
        public static let videoRecording = Self(rawValue: "AVAudioSessionModeVideoRecording")
        public static let voiceChat = Self(rawValue: "AVAudioSessionModeVoiceChat")
        public static let voicePrompt = Self(rawValue: "AVAudioSessionModeVoicePrompt")
    }
}

extension AVAudioSession {
    public struct Location: RawRepresentable, Hashable, Sendable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }

        public static let lower = Self(rawValue: "Lower")
        public static let upper = Self(rawValue: "Upper")
    }
}

extension AVAudioSession {
    public struct Orientation: RawRepresentable, Hashable, Sendable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }

        public static let back = Self(rawValue: "Back")
        public static let bottom = Self(rawValue: "Bottom")
        public static let front = Self(rawValue: "Front")
        public static let left = Self(rawValue: "Left")
        public static let right = Self(rawValue: "Right")
        public static let top = Self(rawValue: "Top")
    }
}

extension AVAudioSession {
    public struct PolarPattern: RawRepresentable, Hashable, Sendable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }

        public static let cardioid = Self(rawValue: "Cardioid")
        public static let omnidirectional = Self(rawValue: "Omnidirectional")
        public static let stereo = Self(rawValue: "Stereo")
        public static let subcardioid = Self(rawValue: "Subcardioid")
    }
}

extension AVAudioSession {
    public struct Port: RawRepresentable, Hashable, Sendable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }

        public static let AVB = Self(rawValue: "AVB")
        public static let HDMI = Self(rawValue: "HDMIOutput")
        public static let PCI = Self(rawValue: "PCI")
        public static let airPlay = Self(rawValue: "AirPlay")
        public static let bluetoothA2DP = Self(rawValue: "BluetoothA2DPOutput")
        public static let bluetoothHFP = Self(rawValue: "BluetoothHFP")
        public static let bluetoothLE = Self(rawValue: "BluetoothLE")
        public static let builtInMic = Self(rawValue: "MicrophoneBuiltIn")
        public static let builtInReceiver = Self(rawValue: "Receiver")
        public static let builtInSpeaker = Self(rawValue: "Speaker")
        public static let carAudio = Self(rawValue: "CarAudio")
        public static let continuityMicrophone = Self(rawValue: "ContinuityMicrophone")
        public static let displayPort = Self(rawValue: "DisplayPort")
        public static let fireWire = Self(rawValue: "FireWire")
        public static let headphones = Self(rawValue: "Headphones")
        public static let headsetMic = Self(rawValue: "MicrophoneWired")
        public static let lineIn = Self(rawValue: "LineIn")
        public static let lineOut = Self(rawValue: "LineOut")
        public static let thunderbolt = Self(rawValue: "Thunderbolt")
        public static let usbAudio = Self(rawValue: "USBAudio")
        public static let virtual = Self(rawValue: "Virtual")
    }
}

extension AVAudioSession {
    @frozen public struct CategoryOptions: OptionSet, BitwiseCopyable, Sendable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }

        public static let mixWithOthers = Self(rawValue: 1)
        public static let duckOthers = Self(rawValue: 2)
        public static let allowBluetooth = Self(rawValue: 4)
        public static let allowBluetoothHFP = Self(rawValue: 4)
        public static let defaultToSpeaker = Self(rawValue: 8)
        public static let interruptSpokenAudioAndMixWithOthers = Self(rawValue: 17)
        public static let allowBluetoothA2DP = Self(rawValue: 32)
        public static let allowAirPlay = Self(rawValue: 64)
        public static let overrideMutedMicrophoneInterruption = Self(rawValue: 128)
        public static let farFieldInput = Self(rawValue: 262144)
        public static let bluetoothHighQualityRecording = Self(rawValue: 524288)
    }
}

extension AVAudioSession {
    @frozen public struct InterruptionOptions: OptionSet, BitwiseCopyable, Sendable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }

        public static let shouldResume = Self(rawValue: 1)
    }
}

extension AVAudioSession {
    @frozen public struct SetActiveOptions: OptionSet, BitwiseCopyable, Sendable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }

        public static let notifyOthersOnDeactivation = Self(rawValue: 1)
    }
}

@frozen public struct AVAudioSessionActivationOptions: OptionSet, BitwiseCopyable, Sendable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
}

extension AVAudioSession {
    public class var availableInputsChangeNotification: NSNotification.Name { .init("AVAudioSessionAvailableInputsChangeNotification") }
    public class var interruptionNotification: NSNotification.Name { .init("AVAudioSessionInterruptionNotification") }
    public class var mediaServicesWereLostNotification: NSNotification.Name { .init("AVAudioSessionMediaServicesWereLostNotification") }
    public class var mediaServicesWereResetNotification: NSNotification.Name { .init("AVAudioSessionMediaServicesWereResetNotification") }
    public class var microphoneInjectionCapabilitiesChangeNotification: NSNotification.Name { .init("AVAudioSessionMicrophoneInjectionCapabilitiesChangeNotification") }
    public class var outputMuteStateChangeNotification: NSNotification.Name { .init("AVAudioSessionOutputMuteStateChangeNotification") }
    public class var renderingCapabilitiesChangeNotification: NSNotification.Name { .init("AVAudioSessionRenderingCapabilitiesChangeNotification") }
    public class var renderingModeChangeNotification: NSNotification.Name { .init("AVAudioSessionRenderingModeChangeNotification") }
    public class var routeChangeNotification: NSNotification.Name { .init("AVAudioSessionRouteChangeNotification") }
    public class var silenceSecondaryAudioHintNotification: NSNotification.Name { .init("AVAudioSessionSilenceSecondaryAudioHintNotification") }
    public class var spatialPlaybackCapabilitiesChangedNotification: NSNotification.Name { .init("AVAudioSessionSpatialPlaybackCapabilitiesChangedNotification") }
    public class var userIntentToUnmuteOutputNotification: NSNotification.Name { .init("AVAudioSessionUserIntentToUnmuteOutputNotification") }
    public class var muteStateKey: String { "AVAudioSessionMuteStateKey" }  // D28
}

public var AVAudioSessionInterruptionOptionKey: String { "AVAudioSessionInterruptionOptionKey" }  // D28
// D28
public var AVAudioSessionInterruptionReasonKey: String { "AVAudioSessionInterruptionReasonKey" }
public var AVAudioSessionInterruptionTypeKey: String { "AVAudioSessionInterruptionTypeKey" }  // D28
public var AVAudioSessionInterruptionWasSuspendedKey: String { "AVAudioSessionInterruptionWasSuspendedKey" }  // D28
public var AVAudioSessionMicrophoneInjectionIsAvailableKey: String { "AVAudioSessionMicrophoneInjectionIsAvailableKey" }  // D28
public var AVAudioSessionRenderingModeNewRenderingModeKey: String { "AVAudioSessionRenderingModeNewRenderingModeKey" }  // D28
public var AVAudioSessionRouteChangePreviousRouteKey: String { "AVAudioSessionRouteChangePreviousRouteKey" }  // D28
public var AVAudioSessionRouteChangeReasonKey: String { "AVAudioSessionRouteChangeReasonKey" }  // D28
public var AVAudioSessionSilenceSecondaryAudioHintTypeKey: String { "AVAudioSessionSilenceSecondaryAudioHintTypeKey" }  // D28
public var AVAudioSessionSpatialAudioEnabledKey: String { "AVAudioSessionSpatializationEnabledKey" }  // D28
