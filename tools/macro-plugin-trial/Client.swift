// SPDX-License-Identifier: Apache-2.0
import UIKit

@attached(member, names: named(doubled))
macro AddMember() = #externalMacro(module: "TrialPlugin", type: "Member")

@attached(peer, names: named(peerValue))
macro AddPeer() = #externalMacro(module: "TrialPlugin", type: "Peer")

@freestanding(expression)
macro increment(_ value: Int) -> Int = #externalMacro(module: "TrialPlugin", type: "Expression")

@AddMember
struct Model {
    let value: Int
}

@AddPeer
func original() -> Int { 3 }

let model = Model(value: original())
let member = model.doubled
let peer = peerValue()
let expression = #increment(member + peer)
precondition(member == 6)
precondition(peer == 7)
precondition(expression == 14)
let view = UIView(frame: .zero)
precondition(view.frame == .zero)
print("member=\(member) peer=\(peer) expression=\(expression) UIKit frame=\(view.frame)")
