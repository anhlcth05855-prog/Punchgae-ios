import Foundation
import AVFoundation
import AudioToolbox

public final class SoundManager {
    public static let shared = SoundManager()
    
    private var isAudioSetup = false
    private let sampleRate: Double = 44100.0
    
    // Cached synthesized audio players to ensure instant zero-latency playback
    private var punchLaunchData: Data?
    private var punchImpactData: Data?
    private var springBoingData: Data?
    private var uncleGruntData: Data?
    private var explosionData: Data?
    private var coinChimeData: Data?
    private var winFanfareData: Data?
    
    private var activePlayers: [AVAudioPlayer] = []
    
    private init() {
        setupAudioSession()
        prepareAudioBuffers()
    }
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            isAudioSetup = true
        } catch {
            print("Failed to configure AVAudioSession: \(error)")
        }
    }
    
    // Synthesize short WAV audio data entirely in-memory
    private func prepareAudioBuffers() {
        punchLaunchData = createWhooshSound()
        punchImpactData = createPunchImpactSound()
        springBoingData = createSpringBoingSound()
        uncleGruntData = createUncleGruntSound()
        explosionData = createExplosionSound()
        coinChimeData = createCoinChimeSound()
        winFanfareData = createWinFanfareSound()
    }
    
    private func playSound(from data: Data?, volume: Float = 1.0) {
        guard GameState.shared.soundEnabled, let data = data else { return }
        
        do {
            let player = try AVAudioPlayer(data: data)
            player.volume = volume
            player.prepareToPlay()
            player.play()
            
            // Clean up finished players
            activePlayers.append(player)
            activePlayers.removeAll { !$0.isPlaying }
        } catch {
            print("Error playing sound: \(error)")
        }
    }
    
    // MARK: - Public Audio Triggers
    public func playPunchLaunch() {
        playSound(from: punchLaunchData, volume: 0.8)
    }
    
    public func playPunchImpact() {
        playSound(from: punchImpactData, volume: 1.0)
    }
    
    public func playSpringStretch() {
        playSound(from: springBoingData, volume: 0.7)
    }
    
    public func playUncleGrunt() {
        playSound(from: uncleGruntData, volume: 0.9)
    }
    
    public func playExplosion() {
        playSound(from: explosionData, volume: 1.0)
    }
    
    public func playCoin() {
        playSound(from: coinChimeData, volume: 0.75)
    }
    
    public func playWinFanfare() {
        playSound(from: winFanfareData, volume: 1.0)
    }
    
    // MARK: - Procedural Waveform & WAV Formatter
    
    // Build a valid WAV file header and PCM 16-bit mono payload
    private func buildWAV(samples: [Int16]) -> Data {
        var data = Data()
        let sampleCount = Int32(samples.count)
        let subchunk2Size = sampleCount * 2 // 16-bit = 2 bytes
        let chunkSize = 36 + subchunk2Size
        
        // RIFF header
        data.append(contentsOf: [0x52, 0x49, 0x46, 0x46]) // "RIFF"
        data.append(withUnsafeBytes(of: chunkSize.littleEndian) { Data($0) })
        data.append(contentsOf: [0x57, 0x41, 0x56, 0x45]) // "WAVE"
        
        // "fmt " chunk
        data.append(contentsOf: [0x66, 0x6D, 0x74, 0x20]) // "fmt "
        let subchunk1Size: Int32 = 16
        data.append(withUnsafeBytes(of: subchunk1Size.littleEndian) { Data($0) })
        let audioFormat: Int16 = 1 // PCM
        data.append(withUnsafeBytes(of: audioFormat.littleEndian) { Data($0) })
        let numChannels: Int16 = 1 // Mono
        data.append(withUnsafeBytes(of: numChannels.littleEndian) { Data($0) })
        let sampleRateInt: Int32 = Int32(self.sampleRate)
        data.append(withUnsafeBytes(of: sampleRateInt.littleEndian) { Data($0) })
        let byteRate: Int32 = sampleRateInt * 2
        data.append(withUnsafeBytes(of: byteRate.littleEndian) { Data($0) })
        let blockAlign: Int16 = 2
        data.append(withUnsafeBytes(of: blockAlign.littleEndian) { Data($0) })
        let bitsPerSample: Int16 = 16
        data.append(withUnsafeBytes(of: bitsPerSample.littleEndian) { Data($0) })
        
        // "data" chunk
        data.append(contentsOf: [0x64, 0x61, 0x74, 0x61]) // "data"
        data.append(withUnsafeBytes(of: subchunk2Size.littleEndian) { Data($0) })
        
        for sample in samples {
            data.append(withUnsafeBytes(of: sample.littleEndian) { Data($0) })
        }
        
        return data
    }
    
    // Fast whoosh swoop
    private func createWhooshSound() -> Data {
        let duration = 0.16
        let totalSamples = Int(sampleRate * duration)
        var samples = [Int16]()
        samples.reserveCapacity(totalSamples)
        
        for i in 0..<totalSamples {
            let t = Double(i) / sampleRate
            let progress = t / duration
            let freq = 450.0 - (progress * 280.0) // 450Hz down to 170Hz
            let env = sin(progress * .pi) // Soft curve
            let noise = Double.random(in: -0.3...0.3)
            let tone = sin(2.0 * .pi * freq * t) + noise
            let sampleVal = Int16(clamping: Int(tone * env * 22000))
            samples.append(sampleVal)
        }
        return buildWAV(samples: samples)
    }
    
    // Meaty Heavy Punch Impact Thud
    private func createPunchImpactSound() -> Data {
        let duration = 0.22
        let totalSamples = Int(sampleRate * duration)
        var samples = [Int16]()
        samples.reserveCapacity(totalSamples)
        
        for i in 0..<totalSamples {
            let t = Double(i) / sampleRate
            let progress = t / duration
            let env = exp(-progress * 14.0) // Sharp exponential decay
            let freq = 160.0 * exp(-progress * 10.0) + 45.0 // Pitch drop
            let tone = sin(2.0 * .pi * freq * t)
            let snapNoise = (i < Int(sampleRate * 0.04)) ? Double.random(in: -1.0...1.0) * 1.5 : 0.0
            let mixed = (tone * 0.8 + snapNoise * 0.6) * env
            let sampleVal = Int16(clamping: Int(mixed * 31000))
            samples.append(sampleVal)
        }
        return buildWAV(samples: samples)
    }
    
    // Cartoon Spring Boing
    private func createSpringBoingSound() -> Data {
        let duration = 0.35
        let totalSamples = Int(sampleRate * duration)
        var samples = [Int16]()
        samples.reserveCapacity(totalSamples)
        
        for i in 0..<totalSamples {
            let t = Double(i) / sampleRate
            let progress = t / duration
            let env = exp(-progress * 6.0)
            let baseFreq = 220.0 + (progress * 180.0) // Ascending spring
            let wobble = sin(2.0 * .pi * 24.0 * t) * 40.0 // 24Hz vibrato
            let tone = sin(2.0 * .pi * (baseFreq + wobble) * t)
            let sampleVal = Int16(clamping: Int(tone * env * 24000))
            samples.append(sampleVal)
        }
        return buildWAV(samples: samples)
    }
    
    // Comical Uncle Yelp / Grunt
    private func createUncleGruntSound() -> Data {
        let duration = 0.28
        let totalSamples = Int(sampleRate * duration)
        var samples = [Int16]()
        samples.reserveCapacity(totalSamples)
        
        for i in 0..<totalSamples {
            let t = Double(i) / sampleRate
            let progress = t / duration
            let env = sin(progress * .pi) * exp(-progress * 3.5)
            // Vocal formant simulation using harmonic addition
            let f0 = 340.0 - (progress * 140.0)
            let v1 = sin(2.0 * .pi * f0 * t)
            let v2 = 0.5 * sin(2.0 * .pi * (f0 * 2.0) * t)
            let v3 = 0.25 * sin(2.0 * .pi * (f0 * 3.0) * t)
            let tone = (v1 + v2 + v3) * env
            let sampleVal = Int16(clamping: Int(tone * 26000))
            samples.append(sampleVal)
        }
        return buildWAV(samples: samples)
    }
    
    // Explosive TNT Boom
    private func createExplosionSound() -> Data {
        let duration = 0.5
        let totalSamples = Int(sampleRate * duration)
        var samples = [Int16]()
        samples.reserveCapacity(totalSamples)
        
        for i in 0..<totalSamples {
            let t = Double(i) / sampleRate
            let progress = t / duration
            let env = exp(-progress * 7.0)
            let subBass = sin(2.0 * .pi * 55.0 * t)
            let noise = Double.random(in: -1.0...1.0)
            let mixed = (noise * 0.75 + subBass * 0.4) * env
            let sampleVal = Int16(clamping: Int(mixed * 30000))
            samples.append(sampleVal)
        }
        return buildWAV(samples: samples)
    }
    
    // Coin Pickup Chime
    private func createCoinChimeSound() -> Data {
        let duration = 0.25
        let totalSamples = Int(sampleRate * duration)
        var samples = [Int16]()
        samples.reserveCapacity(totalSamples)
        
        for i in 0..<totalSamples {
            let t = Double(i) / sampleRate
            let progress = t / duration
            let env = exp(-progress * 12.0)
            let freq: Double = (progress < 0.35) ? 987.77 : 1318.51 // B5 to E6
            let tone = sin(2.0 * .pi * freq * t)
            let harmonic = 0.3 * sin(2.0 * .pi * (freq * 2.0) * t)
            let sampleVal = Int16(clamping: Int((tone + harmonic) * env * 24000))
            samples.append(sampleVal)
        }
        return buildWAV(samples: samples)
    }
    
    // Victory Fanfare Arpeggio (C5 - E5 - G5 - C6)
    private func createWinFanfareSound() -> Data {
        let duration = 0.7
        let totalSamples = Int(sampleRate * duration)
        var samples = [Int16]()
        samples.reserveCapacity(totalSamples)
        
        let notes: [Double] = [523.25, 659.25, 783.99, 1046.50] // C5, E5, G5, C6
        let noteLength = duration / Double(notes.count)
        
        for i in 0..<totalSamples {
            let t = Double(i) / sampleRate
            let noteIndex = min(Int(t / noteLength), notes.count - 1)
            let noteTime = t.truncatingRemainder(dividingBy: noteLength)
            let env = exp(-noteTime * 7.0)
            let freq = notes[noteIndex]
            let tone = sin(2.0 * .pi * freq * t) + 0.35 * sin(2.0 * .pi * (freq * 2.0) * t)
            let sampleVal = Int16(clamping: Int(tone * env * 25000))
            samples.append(sampleVal)
        }
        return buildWAV(samples: samples)
    }
}
