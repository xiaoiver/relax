import Foundation
import AVFoundation
import Combine

class AudioManager: NSObject, ObservableObject {
    @Published var currentAudio: AudioItem?
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var audioQueue: [AudioItem] = []
    @Published var isGenerating = false
    
    private var audioPlayer: AVAudioPlayer?
    private var timer: Timer?
    
    override init() {
        super.init()
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("音频会话设置失败: \(error)")
        }
    }
    
    // 生成冥想音频（模拟）
    func generateMeditationAudio(config: MeditationConfig) {
        isGenerating = true
        
        // 模拟音频生成过程
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.isGenerating = false
            
            // 创建模拟音频文件
            let audioItem = self.createMockAudioItem(config: config)
            self.audioQueue.append(audioItem)
            
            // 如果当前没有播放音频，自动开始播放
            if self.currentAudio == nil {
                self.playAudio(audioItem)
            }
        }
    }
    
    private func createMockAudioItem(config: MeditationConfig) -> AudioItem {
        // 创建模拟音频（实际应用中这里会是真实的AI生成音频）
        let title = "\(config.environment.rawValue) - \(config.voiceType.rawValue)"
        
        return AudioItem(
            title: title,
            duration: config.duration.seconds,
            url: Bundle.main.url(forResource: "meditation_sample", withExtension: "mp3"),
            config: config,
            createdAt: Date()
        )
    }
    
    // 播放音频
    func playAudio(_ audioItem: AudioItem) {
        currentAudio = audioItem
        
        // 创建模拟播放（实际应用中会播放真实音频文件）
        duration = audioItem.duration
        currentTime = 0
        isPlaying = true
        
        startTimer()
    }
    
    // 暂停/恢复播放
    func togglePlayback() {
        isPlaying.toggle()
        
        if isPlaying {
            startTimer()
        } else {
            stopTimer()
        }
    }
    
    // 停止播放
    func stopPlayback() {
        isPlaying = false
        currentTime = 0
        stopTimer()
    }
    
    // 跳转到指定时间
    func seekTo(time: TimeInterval) {
        currentTime = min(max(0, time), duration)
    }
    
    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if self.isPlaying {
                self.currentTime += 0.1
                if self.currentTime >= self.duration {
                    self.playbackDidFinish()
                }
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func playbackDidFinish() {
        isPlaying = false
        currentTime = 0
        stopTimer()
        
        // 播放下一首
        if let currentIndex = audioQueue.firstIndex(where: { $0.id == currentAudio?.id }),
           currentIndex + 1 < audioQueue.count {
            playAudio(audioQueue[currentIndex + 1])
        }
    }
    
    // 移除音频
    func removeAudio(_ audioItem: AudioItem) {
        audioQueue.removeAll { $0.id == audioItem.id }
        
        if currentAudio?.id == audioItem.id {
            stopPlayback()
            currentAudio = nil
        }
    }
    
    deinit {
        stopTimer()
    }
} 