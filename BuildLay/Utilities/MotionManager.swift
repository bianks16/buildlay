//
//  MotionManager.swift
//  BuildLay
//
//  Thin CoreMotion wrapper for the O3 parallax. No-op on the simulator.
//

import Foundation
import CoreMotion
import Combine

final class MotionManager: ObservableObject {
    @Published var roll: Double = 0
    @Published var pitch: Double = 0

    private let manager = CMMotionManager()

    func start() {
        guard manager.isDeviceMotionAvailable else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 30.0
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self = self, let m = motion else { return }
            // Clamp so the parallax stays subtle.
            self.roll = max(min(m.attitude.roll, 0.6), -0.6)
            self.pitch = max(min(m.attitude.pitch, 0.6), -0.6)
        }
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
        roll = 0
        pitch = 0
    }

    deinit { stop() }
}
