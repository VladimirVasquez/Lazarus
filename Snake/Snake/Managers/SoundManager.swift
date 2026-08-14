import AVFoundation

/// Generates 8-bit style sound effects programmatically using AVAudioEngine.
/// No audio files required — all sounds are synthesized at runtime.
final class SoundManager {
    
    static let shared = SoundManager()
    
    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private let sampleRate: Double = 44100
    
    // MARK: - Init
    
    private init() {
        setupEngine()
    }
    
    private func setupEngine() {
        engine.attach(playerNode)
        engine.connect(playerNode, to: engine.mainMixerNode, format: nil)
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            try engine.start()
        } catch {
            print("SoundManager: engine failed to start — \(error)")
        }
    }
    
    // MARK: - Public API
    
    /// Short ascending "blip" — played when the snake eats food.
    func playEat() {
        play(waveform: .square,
             frequencies: [440, 660],
             durations:   [0.04, 0.06],
             amplitude: 0.18)
    }
    
    /// Descending "death" sound — played when the snake dies.
    func playDie() {
        play(waveform: .square,
             frequencies: [300, 200, 100],
             durations:   [0.08, 0.08, 0.14],
             amplitude: 0.22)
    }
    
    /// Short UI "tick" — played on menu taps.
    func playTick() {
        play(waveform: .square,
             frequencies: [800],
             durations:   [0.025],
             amplitude: 0.10)
    }
    
    /// Celebratory ascending arpeggio — new high score.
    func playNewRecord() {
        play(waveform: .square,
             frequencies: [523, 659, 784, 1047],
             durations:   [0.07, 0.07, 0.07, 0.14],
             amplitude: 0.18)
    }
    
    // MARK: - Synthesis Engine
    
    private enum Waveform { case square, sine }
    
    /// Synthesizes a multi-note sequence and schedules it on the player node.
    private func play(waveform: Waveform,
                      frequencies: [Double],
                      durations: [Double],
                      amplitude: Float) {
        
        guard engine.isRunning else { return }
        
        // Total frames needed
        let totalFrames = zip(frequencies, durations).reduce(0) { acc, pair in
            acc + AVAudioFrameCount(pair.1 * sampleRate)
        }
        
        guard totalFrames > 0,
              let buffer = AVAudioPCMBuffer(pcmFormat: engine.mainMixerNode.outputFormat(forBus: 0),
                                           frameCapacity: totalFrames) else { return }
        
        buffer.frameLength = totalFrames
        guard let channelData = buffer.floatChannelData?[0] else { return }
        
        var frameOffset = 0
        for (freq, dur) in zip(frequencies, durations) {
            let frameCount = Int(dur * sampleRate)
            for f in 0..<frameCount {
                let t = Double(f) / sampleRate
                let sample: Float
                switch waveform {
                case .square:
                    sample = amplitude * (sin(2 * .pi * freq * t) >= 0 ? 1.0 : -1.0)
                case .sine:
                    sample = amplitude * Float(sin(2 * .pi * freq * t))
                }
                // Simple linear fade-out per note (avoids clicks)
                let envelope = Float(1.0 - Double(f) / Double(frameCount) * 0.5)
                channelData[frameOffset + f] = sample * envelope
            }
            frameOffset += frameCount
        }
        
        playerNode.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        if !playerNode.isPlaying { playerNode.play() }
    }
}
