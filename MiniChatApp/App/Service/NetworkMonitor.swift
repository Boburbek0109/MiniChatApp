//
//  NetworkMonitor.swift
//  MiniChatApp
//
//  Created by Bobur Sobirjanov on 12/10/26.
//

import Network
import Foundation

@MainActor
@Observable

final class NetworkMonitor {
    private(set) var path: NWPath?
    private var monitor: NWPathMonitor?
    
    func startMonitor() async {
        for await path in pathUpdateStream() {
            self.path = path
            print("Path updated:", path.status)
        }
    }
    
    private func stopMonitor() {
        monitor?.cancel()
        monitor = nil
        print("Monitor stopped")
    }
    
    func pathUpdateStream() -> AsyncStream<NWPath> {
        AsyncStream { continuation in
            monitor = NWPathMonitor()
            
            monitor?.pathUpdateHandler = { path in
                print("Network changed:", path.status)
                continuation.yield(path)
            }
            
            monitor?.start(queue: .global(qos: .background))
            
            continuation.onTermination = { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.stopMonitor()
                }
            }
        }
    }
    
    var isConnected: Bool? {
        guard let path = self.path else {
            return nil
        }
        return path.status == .satisfied
    }
}
