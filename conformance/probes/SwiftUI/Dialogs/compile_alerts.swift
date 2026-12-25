// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_Dialogs_compile_alerts(_ r: Recorder) {
    let alertKey = { (base: Color, title: LocalizedStringKey, shown: Binding<Bool>) in
        base.alert(title, isPresented: shown, actions: { Button("OK") {} })
    }
    let alertKeyValue = { (base: Color, title: LocalizedStringKey, shown: Binding<Bool>, value: Int?) in
        base.alert(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} })
    }
    let alertKeyMessage = { (base: Color, title: LocalizedStringKey, shown: Binding<Bool>) in
        base.alert(title, isPresented: shown, actions: { Button("OK") {} }, message: { Text("m") })
    }
    let alertKeyMessageValue = { (base: Color, title: LocalizedStringKey, shown: Binding<Bool>, value: Int?) in
        base.alert(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} }, message: { (n: Int) in Text(String(n)) })
    }
    let alertText = { (base: Color, title: Text, shown: Binding<Bool>) in
        base.alert(title, isPresented: shown, actions: { Button("OK") {} })
    }
    let alertTextValue = { (base: Color, title: Text, shown: Binding<Bool>, value: Int?) in
        base.alert(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} })
    }
    let alertTextMessage = { (base: Color, title: Text, shown: Binding<Bool>) in
        base.alert(title, isPresented: shown, actions: { Button("OK") {} }, message: { Text("m") })
    }
    let alertTextMessageValue = { (base: Color, title: Text, shown: Binding<Bool>, value: Int?) in
        base.alert(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} }, message: { (n: Int) in Text(String(n)) })
    }
    let alertString = { (base: Color, title: String, shown: Binding<Bool>) in
        base.alert(title, isPresented: shown, actions: { Button("OK") {} })
    }
    let alertStringValue = { (base: Color, title: String, shown: Binding<Bool>, value: Int?) in
        base.alert(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} })
    }
    let alertStringMessage = { (base: Color, title: String, shown: Binding<Bool>) in
        base.alert(title, isPresented: shown, actions: { Button("OK") {} }, message: { Text("m") })
    }
    let alertStringMessageValue = { (base: Color, title: String, shown: Binding<Bool>, value: Int?) in
        base.alert(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} }, message: { (n: Int) in Text(String(n)) })
    }
    let alertResource = { (base: Color, title: LocalizedStringResource, shown: Binding<Bool>) in
        base.alert(title, isPresented: shown, actions: { Button("OK") {} })
    }
    let alertResourceValue = { (base: Color, title: LocalizedStringResource, shown: Binding<Bool>, value: Int?) in
        base.alert(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} })
    }
    let alertResourceMessage = { (base: Color, title: LocalizedStringResource, shown: Binding<Bool>) in
        base.alert(title, isPresented: shown, actions: { Button("OK") {} }, message: { Text("m") })
    }
    let alertResourceMessageValue = { (base: Color, title: LocalizedStringResource, shown: Binding<Bool>, value: Int?) in
        base.alert(title, isPresented: shown, presenting: value, actions: { (n: Int) in Button(String(n)) {} }, message: { (n: Int) in Text(String(n)) })
    }
    _ = (alertKey,
         alertKeyValue,
         alertKeyMessage,
         alertKeyMessageValue,
         alertText,
         alertTextValue,
         alertTextMessage,
         alertTextMessageValue,
         alertString,
         alertStringValue,
         alertStringMessage,
         alertStringMessageValue,
         alertResource,
         alertResourceValue,
         alertResourceMessage,
         alertResourceMessageValue)
    r.record("compiles", true)
}
