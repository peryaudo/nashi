// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_Dialogs_compile_confirmation_dialogs(_ r: Recorder) {
    let confirmationDialogKey = { (base: Color, title: LocalizedStringKey, shown: Binding<Bool>, visibility: Visibility) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, actions: { Button("OK") {} })
    }
    let confirmationDialogKeyDefault = { (base: Color, title: LocalizedStringKey, shown: Binding<Bool>) in
        base.confirmationDialog(title, isPresented: shown, actions: { Button("OK") {} })
    }
    let confirmationDialogKeyValue = { (base: Color, title: LocalizedStringKey, shown: Binding<Bool>, visibility: Visibility, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, presenting: value, actions: { (n: Int) in Button(String(n)) {} })
    }
    let confirmationDialogKeyValueDefault = { (base: Color, title: LocalizedStringKey, shown: Binding<Bool>, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} })
    }
    let confirmationDialogKeyMessage = { (base: Color, title: LocalizedStringKey, shown: Binding<Bool>, visibility: Visibility) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, actions: { Button("OK") {} }, message: { Text("m") })
    }
    let confirmationDialogKeyMessageDefault = { (base: Color, title: LocalizedStringKey, shown: Binding<Bool>) in
        base.confirmationDialog(title, isPresented: shown, actions: { Button("OK") {} }, message: { Text("m") })
    }
    let confirmationDialogKeyMessageValue = { (base: Color, title: LocalizedStringKey, shown: Binding<Bool>, visibility: Visibility, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, presenting: value, actions: { (n: Int) in Button(String(n)) {} }, message: { (n: Int) in Text(String(n)) })
    }
    let confirmationDialogKeyMessageValueDefault = { (base: Color, title: LocalizedStringKey, shown: Binding<Bool>, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} }, message: { (n: Int) in Text(String(n)) })
    }
    let confirmationDialogText = { (base: Color, title: Text, shown: Binding<Bool>, visibility: Visibility) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, actions: { Button("OK") {} })
    }
    let confirmationDialogTextDefault = { (base: Color, title: Text, shown: Binding<Bool>) in
        base.confirmationDialog(title, isPresented: shown, actions: { Button("OK") {} })
    }
    let confirmationDialogTextValue = { (base: Color, title: Text, shown: Binding<Bool>, visibility: Visibility, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, presenting: value, actions: { (n: Int) in Button(String(n)) {} })
    }
    let confirmationDialogTextValueDefault = { (base: Color, title: Text, shown: Binding<Bool>, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} })
    }
    let confirmationDialogTextMessage = { (base: Color, title: Text, shown: Binding<Bool>, visibility: Visibility) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, actions: { Button("OK") {} }, message: { Text("m") })
    }
    let confirmationDialogTextMessageDefault = { (base: Color, title: Text, shown: Binding<Bool>) in
        base.confirmationDialog(title, isPresented: shown, actions: { Button("OK") {} }, message: { Text("m") })
    }
    let confirmationDialogTextMessageValue = { (base: Color, title: Text, shown: Binding<Bool>, visibility: Visibility, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, presenting: value, actions: { (n: Int) in Button(String(n)) {} }, message: { (n: Int) in Text(String(n)) })
    }
    let confirmationDialogTextMessageValueDefault = { (base: Color, title: Text, shown: Binding<Bool>, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} }, message: { (n: Int) in Text(String(n)) })
    }
    let confirmationDialogString = { (base: Color, title: String, shown: Binding<Bool>, visibility: Visibility) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, actions: { Button("OK") {} })
    }
    let confirmationDialogStringDefault = { (base: Color, title: String, shown: Binding<Bool>) in
        base.confirmationDialog(title, isPresented: shown, actions: { Button("OK") {} })
    }
    let confirmationDialogStringValue = { (base: Color, title: String, shown: Binding<Bool>, visibility: Visibility, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, presenting: value, actions: { (n: Int) in Button(String(n)) {} })
    }
    let confirmationDialogStringValueDefault = { (base: Color, title: String, shown: Binding<Bool>, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} })
    }
    let confirmationDialogStringMessage = { (base: Color, title: String, shown: Binding<Bool>, visibility: Visibility) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, actions: { Button("OK") {} }, message: { Text("m") })
    }
    let confirmationDialogStringMessageDefault = { (base: Color, title: String, shown: Binding<Bool>) in
        base.confirmationDialog(title, isPresented: shown, actions: { Button("OK") {} }, message: { Text("m") })
    }
    let confirmationDialogStringMessageValue = { (base: Color, title: String, shown: Binding<Bool>, visibility: Visibility, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, presenting: value, actions: { (n: Int) in Button(String(n)) {} }, message: { (n: Int) in Text(String(n)) })
    }
    let confirmationDialogStringMessageValueDefault = { (base: Color, title: String, shown: Binding<Bool>, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} }, message: { (n: Int) in Text(String(n)) })
    }
    let confirmationDialogResource = { (base: Color, title: LocalizedStringResource, shown: Binding<Bool>, visibility: Visibility) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, actions: { Button("OK") {} })
    }
    let confirmationDialogResourceDefault = { (base: Color, title: LocalizedStringResource, shown: Binding<Bool>) in
        base.confirmationDialog(title, isPresented: shown, actions: { Button("OK") {} })
    }
    let confirmationDialogResourceValue = { (base: Color, title: LocalizedStringResource, shown: Binding<Bool>, visibility: Visibility, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, presenting: value, actions: { (n: Int) in Button(String(n)) {} })
    }
    let confirmationDialogResourceValueDefault = { (base: Color, title: LocalizedStringResource, shown: Binding<Bool>, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} })
    }
    let confirmationDialogResourceMessage = { (base: Color, title: LocalizedStringResource, shown: Binding<Bool>, visibility: Visibility) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, actions: { Button("OK") {} }, message: { Text("m") })
    }
    let confirmationDialogResourceMessageDefault = { (base: Color, title: LocalizedStringResource, shown: Binding<Bool>) in
        base.confirmationDialog(title, isPresented: shown, actions: { Button("OK") {} }, message: { Text("m") })
    }
    let confirmationDialogResourceMessageValue = { (base: Color, title: LocalizedStringResource, shown: Binding<Bool>, visibility: Visibility, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, titleVisibility: visibility, presenting: value, actions: { (n: Int) in Button(String(n)) {} }, message: { (n: Int) in Text(String(n)) })
    }
    let confirmationDialogResourceMessageValueDefault = { (base: Color, title: LocalizedStringResource, shown: Binding<Bool>, value: Int?) in
        base.confirmationDialog(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} }, message: { (n: Int) in Text(String(n)) })
    }
    _ = (confirmationDialogKey,
         confirmationDialogKeyDefault,
         confirmationDialogKeyValue,
         confirmationDialogKeyValueDefault,
         confirmationDialogKeyMessage,
         confirmationDialogKeyMessageDefault,
         confirmationDialogKeyMessageValue,
         confirmationDialogKeyMessageValueDefault,
         confirmationDialogText,
         confirmationDialogTextDefault,
         confirmationDialogTextValue,
         confirmationDialogTextValueDefault,
         confirmationDialogTextMessage,
         confirmationDialogTextMessageDefault,
         confirmationDialogTextMessageValue,
         confirmationDialogTextMessageValueDefault,
         confirmationDialogString,
         confirmationDialogStringDefault,
         confirmationDialogStringValue,
         confirmationDialogStringValueDefault,
         confirmationDialogStringMessage,
         confirmationDialogStringMessageDefault,
         confirmationDialogStringMessageValue,
         confirmationDialogStringMessageValueDefault,
         confirmationDialogResource,
         confirmationDialogResourceDefault,
         confirmationDialogResourceValue,
         confirmationDialogResourceValueDefault,
         confirmationDialogResourceMessage,
         confirmationDialogResourceMessageDefault,
         confirmationDialogResourceMessageValue,
         confirmationDialogResourceMessageValueDefault)
    r.record("compiles", true)
}
