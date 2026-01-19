//
//  ContentView.swift
//  TelePresenceControl
//
//  Created by luke zhang on 2026/1/19.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var sip = SipManager()
    @State private var callee = "1000"   // 先默认一个分机号

    var body: some View {
        VStack(spacing: 12) {
            Text("TelePresenceControl")
                .font(.title2)

            Text(sip.statusText)
                .multilineTextAlignment(.center)
                .padding()

            HStack {
                Button("Start Core") { sip.startCore() }
                Button("Stop Core") { sip.stopCore() }
            }
            
            Divider().padding(.vertical)

            Button("Register SIP") {
                sip.registerSIP(domain: "10.101.1.130", username: "1003", password: "123123", transport: "udp")
            }
            
            Divider().padding(.vertical, 6)

            HStack {
                TextField("Callee (number or sip:uri)", text: $callee)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 260)

                Button("Call") { sip.call(to: callee) }
                Button("Hangup") { sip.hangup() }
            }
        }
        .padding()
        .frame(width: 520, height: 320)
    }
}

#Preview {
    ContentView()
}
