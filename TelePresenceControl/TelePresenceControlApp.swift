//
//  TelePresenceControlApp.swift
//  TelePresenceControl
//
//  Created by luke zhang on 2026/1/19.
//

import SwiftUI

@main
struct TelePresenceControlApp: App {
    @StateObject private var sip = SipManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(sip)
                .task {
                    sip.startCoreIfNeeded()
                }
        }
        
        Settings {
            SettingsView()
        }
}
}
