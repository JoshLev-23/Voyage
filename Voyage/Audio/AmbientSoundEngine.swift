import AVFoundation
import Combine

/// Procedurally generates a looping ocean-wave ambience (filtered brown
/// noise with a slow swell envelope) using AVAudioEngine, so the app
/// doesn't need to bundle any audio assets or third-party sound files.
@MainActor
final class AmbientSoundEngine: ObservableObject {
    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private var isRunning = false

    func start() {
        guard !isRunning else { return }
        configureAudioSession()

        let sampleRate = engine.outputNode.inputFormat(forBus: 0).sampleRate
        guard sampleRate > 0, let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else {
            return
        }

        // State captured directly by the render closure (not `self`) so the
        // real-time audio thread never touches a main-actor-isolated instance.
        var brown = 0.0
        var wavePhase = 0.0
        let waveFrequency = 0.16 // Hz — roughly one swell every 6 seconds

        let node = AVAudioSourceNode { _, _, frameCount, audioBufferList in
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)

            for frame in 0..<Int(frameCount) {
                let white = Double.random(in: -1...1)
                brown += 0.02 * white
                brown = max(-1, min(1, brown))
                brown *= 0.999

                wavePhase += waveFrequency / sampleRate
                if wavePhase > 1 { wavePhase -= 1 }
                let swell = (sin(2 * Double.pi * wavePhase) + 1) / 2
                let envelope = 0.22 + swell * 0.5

                let sample = Float(brown * envelope * 0.3)

                for buffer in buffers {
                    let pointer = UnsafeMutableBufferPointer<Float>(buffer)
                    if frame < pointer.count {
                        pointer[frame] = sample
                    }
                }
            }
            return noErr
        }

        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)
        sourceNode = node

        do {
            try engine.start()
            isRunning = true
        } catch {
            print("AmbientSoundEngine failed to start: \(error)")
        }
    }

    func stop() {
        guard isRunning else { return }
        engine.stop()
        if let sourceNode {
            engine.detach(sourceNode)
        }
        sourceNode = nil
        isRunning = false
        deactivateAudioSession()
    }

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.ambient, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            print("AmbientSoundEngine audio session error: \(error)")
        }
    }

    private func deactivateAudioSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
