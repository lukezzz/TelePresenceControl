//
//  SettingsView.swift
//  TelePresenceControl
//
//  Created by luke zhang on 2026/1/21.
//

import SwiftUI

struct SettingsView: View {
    // 用 AppStorage 直接持久化到 UserDefaults
    @AppStorage("sip.domain") private var domain: String = "10.101.1.130"
    @AppStorage("sip.username") private var username: String = "1003"
    @AppStorage("sip.password") private var password: String = "123123"
    @AppStorage("sip.transport") private var transport: String = "udp"
    @AppStorage("sip.stun") private var stunServer: String = ""

    var body: some View {
        Form {
            Section("SIP Account") {
                TextField("Server / Domain", text: $domain)
                    .disableAutocorrection(true)

                TextField("Username", text: $username)
                    .disableAutocorrection(true)

                SecureField("Password", text: $password)

                Picker("Transport", selection: $transport) {
                    Text("UDP").tag("udp")
                    Text("TCP").tag("tcp")
                    Text("TLS").tag("tls")
                }
                .pickerStyle(.segmented)
            }

            Section("NAT / STUN (Optional)") {
                TextField("STUN server", text: $stunServer)
                    .disableAutocorrection(true)
            }

            Section {
                Text("Changes are saved automatically.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .frame(width: 520)
    }
}
