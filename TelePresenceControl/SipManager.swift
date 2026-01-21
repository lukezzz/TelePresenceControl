//
//  SipManager.swift
//  TelePresenceControl
//
//  Created by luke zhang on 2026/1/19.
//

import Foundation
import Combine
import linphonesw
import AppKit

final class SipManager: ObservableObject {
    @Published var statusText: String = "Idle"

    private var core: Core?
    private var iterateTimer: Timer?

    // MARK: - Core Start / Stop

    func startCore() {
        statusText = "Starting Core..."

        do {
            let factory = Factory.Instance
            let c = try factory.createCore(configPath: "", factoryConfigPath: "", systemContext: nil)
            core = c

            // 注册回调监听
            c.addDelegate(delegate: self)

            try c.start()

            // 启动 runloop
            iterateTimer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { [weak self] _ in
                self?.core?.iterate()
            }

            statusText = "Core started"

        } catch {
            statusText = "Core start failed: \(error)"
        }
    }

    func stopCore() {
        iterateTimer?.invalidate()
        iterateTimer = nil

        core?.stop()
        core = nil

        statusText = "Core stopped"
    }
    
    func startCoreIfNeeded() {
        guard core == nil else { return }
        startCore()
    }

    // MARK: - SIP Registration

    func registerSIP(domain: String, username: String, password: String, transport: String = "udp") {
        guard let core = core else {
            statusText = "Core not started"
            return
        }

        statusText = "Registering..."

        do {
            // 1. 添加 AuthInfo
            let authInfo = try Factory.Instance.createAuthInfo(
                username: username,
                userid: username,
                passwd: password,
                ha1: "",
                realm: "",
                domain: domain
            )
            core.addAuthInfo(info: authInfo)

            // 2. 创建 AccountParams
            let params = try core.createAccountParams()

            // 设置 Identity（sip:1003@10.101.1.130）
            let identityUri = "sip:\(username)@\(domain)"
            let identityAddr = try Factory.Instance.createAddress(addr: identityUri)
            try params.setIdentityaddress(newValue: identityAddr)

            // 设置 Server（serverAddress + transport）
            let serverUri = "sip:\(domain);transport=\(transport)"
            let serverAddr = try Factory.Instance.createAddress(addr: serverUri)
            try params.setServeraddress(newValue: serverAddr)

            // 启用注册
            params.registerEnabled = true

            // 3. 创建 account 并注册
            let account = try core.createAccount(params: params)
            try core.addAccount(account: account)
            core.defaultAccount = account

        } catch {
            statusText = "Register error: \(error)"
        }
    }
    
    // MARK: - Call Control

    func call(to sipUriOrNumber: String) {
        guard let core = core else {
            statusText = "Core not started"
            return
        }
        guard core.defaultAccount != nil else {
            statusText = "Not registered"
            return
        }

        do {
            let callee: Address

            // 允许你输入 “1000” 这种分机号：自动补成 sip:1000@domain
            if sipUriOrNumber.contains("sip:") {
                callee = try Factory.Instance.createAddress(addr: sipUriOrNumber)
            } else {
                // 用你注册的 domain 拼出来
                // 注意：这里用你的 FreeSWITCH 地址
                let domain = "10.101.1.130"
                callee = try Factory.Instance.createAddress(addr: "sip:\(sipUriOrNumber)@\(domain)")
            }

            let params = try core.createCallParams(call: nil)
            
            params.audioEnabled = true
            params.videoEnabled = true

            _ = try core.inviteAddressWithParams(addr: callee, params: params)
            statusText = "Calling \(callee.asString())"
        } catch {
            statusText = "Call error: \(error)"
        }
    }

    func hangup() {
        guard let core = core else { return }
        if let call = core.currentCall {
            do {
                try call.terminate()
                statusText = "Hangup"
            } catch {
                statusText = "Hangup error: \(error)"
            }
        } else {
            statusText = "No active call"
        }
    }
    
    func remoteVideoNSView() -> NSView? {
        core?.nativeVideoWindowId as? NSView
    }

    func localPreviewNSView() -> NSView? {
        core?.nativePreviewWindowId as? NSView
    }
}

// MARK: - Linphone Core Delegate

extension SipManager: CoreDelegate {
    func onRegistrationStateChanged(core: Core, acc: Account, cstate: RegistrationState, message: String) {
        DispatchQueue.main.async { [weak self] in
            self?.statusText = "Reg: \(cstate) — \(message)"
        }
    }
    func onAccountRegistrationStateChanged(core: Core,
                                           account: Account,
                                           state: RegistrationState,
                                           message: String) {
        DispatchQueue.main.async { [weak self] in
            self?.statusText = "RegState: \(state) — \(message)"
        }
    }
}
