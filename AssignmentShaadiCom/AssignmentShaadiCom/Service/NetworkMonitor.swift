//
//  NetworkMonitor.swift
//  AssignmentShaadiCom
//
//  Monitors device connectivity using NWPathMonitor.
//  Exposes an AsyncStream so the ViewModel can observe changes
//  and auto-sync when the device reconnects.
//

import Foundation
import Network
import Combine

// MARK: - NetworkMonitor
final class NetworkMonitor: ObservableObject {

    static let shared = NetworkMonitor()

    @Published private(set) var isConnected: Bool = true

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.future.AssignmentShaadiCom.NetworkMonitor")
    private var continuation: AsyncStream<Bool>.Continuation?

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                let connected = (path.status == .satisfied)
                self?.isConnected = connected
                self?.continuation?.yield(connected)
            }
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
        continuation?.finish()
    }

    /// AsyncStream that emits connectivity state changes for observation via `for await`.
    var connectivityStream: AsyncStream<Bool> {
        AsyncStream { [weak self] continuation in
            self?.continuation = continuation
            continuation.yield(self?.isConnected ?? false)
        }
    }
}
