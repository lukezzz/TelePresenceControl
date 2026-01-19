//
//  VideoView.swift.swift
//  TelePresenceControl
//
//  Created by luke zhang on 2026/1/19.
//

import SwiftUI
import AppKit
import linphonesw

struct LinphoneVideoView: NSViewRepresentable {
    let makeView: () -> NSView

    func makeNSView(context: Context) -> NSView {
        makeView()
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        // no-op
    }
}
