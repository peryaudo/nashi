// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_fixed_identity(_ r: Recorder) {
    let first_black = UIColor.black
    let second_black = UIColor.black
    r.record("black", first_black === second_black)
    let first_darkGray = UIColor.darkGray
    let second_darkGray = UIColor.darkGray
    r.record("darkGray", first_darkGray === second_darkGray)
    let first_gray = UIColor.gray
    let second_gray = UIColor.gray
    r.record("gray", first_gray === second_gray)
    let first_lightGray = UIColor.lightGray
    let second_lightGray = UIColor.lightGray
    r.record("lightGray", first_lightGray === second_lightGray)
    let first_white = UIColor.white
    let second_white = UIColor.white
    r.record("white", first_white === second_white)
    let first_clear = UIColor.clear
    let second_clear = UIColor.clear
    r.record("clear", first_clear === second_clear)
    let first_red = UIColor.red
    let second_red = UIColor.red
    r.record("red", first_red === second_red)
    let first_green = UIColor.green
    let second_green = UIColor.green
    r.record("green", first_green === second_green)
    let first_blue = UIColor.blue
    let second_blue = UIColor.blue
    r.record("blue", first_blue === second_blue)
    let first_cyan = UIColor.cyan
    let second_cyan = UIColor.cyan
    r.record("cyan", first_cyan === second_cyan)
    let first_magenta = UIColor.magenta
    let second_magenta = UIColor.magenta
    r.record("magenta", first_magenta === second_magenta)
    let first_yellow = UIColor.yellow
    let second_yellow = UIColor.yellow
    r.record("yellow", first_yellow === second_yellow)
    let first_brown = UIColor.brown
    let second_brown = UIColor.brown
    r.record("brown", first_brown === second_brown)
    let first_orange = UIColor.orange
    let second_orange = UIColor.orange
    r.record("orange", first_orange === second_orange)
    let first_purple = UIColor.purple
    let second_purple = UIColor.purple
    r.record("purple", first_purple === second_purple)
    let first_darkText = UIColor.darkText
    let second_darkText = UIColor.darkText
    r.record("darkText", first_darkText === second_darkText)
    let first_lightText = UIColor.lightText
    let second_lightText = UIColor.lightText
    r.record("lightText", first_lightText === second_lightText)
}
