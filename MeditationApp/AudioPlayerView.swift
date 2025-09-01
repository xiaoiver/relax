import SwiftUI

struct AudioPlayerView: View {
    @EnvironmentObject var audioManager: AudioManager
    @State private var isDragging = false
    
    var body: some View {
        if let currentAudio = audioManager.currentAudio {
            VStack(spacing: 0) {
                // 进度条
                ProgressView(value: audioManager.currentTime, total: audioManager.duration)
                    .progressViewStyle(LinearProgressViewStyle(tint: .white))
                    .background(Color.white.opacity(0.3))
                
                // 播放器主体
                HStack(spacing: 16) {
                    // 音频信息
                    VStack(alignment: .leading, spacing: 4) {
                        Text(currentAudio.title)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .lineLimit(1)
                        
                        Text(formatTime(audioManager.currentTime) + " / " + formatTime(audioManager.duration))
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                    
                    // 播放控制按钮
                    HStack(spacing: 20) {
                        // 上一首按钮
                        Button(action: previousTrack) {
                            Image(systemName: "backward.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                        }
                        
                        // 播放/暂停按钮
                        Button(action: {
                            audioManager.togglePlayback()
                        }) {
                            Image(systemName: audioManager.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                .font(.title)
                                .foregroundColor(.white)
                        }
                        
                        // 下一首按钮
                        Button(action: nextTrack) {
                            Image(systemName: "forward.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            .background(
                // 模糊背景
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        LinearGradient(
                            colors: [
                                Color.blue.opacity(0.7),
                                Color.purple.opacity(0.7)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            )
            .cornerRadius(0)
            .transition(.move(edge: .bottom))
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    private func previousTrack() {
        guard let currentAudio = audioManager.currentAudio,
              let currentIndex = audioManager.audioQueue.firstIndex(where: { $0.id == currentAudio.id }),
              currentIndex > 0 else { return }
        
        audioManager.playAudio(audioManager.audioQueue[currentIndex - 1])
    }
    
    private func nextTrack() {
        guard let currentAudio = audioManager.currentAudio,
              let currentIndex = audioManager.audioQueue.firstIndex(where: { $0.id == currentAudio.id }),
              currentIndex + 1 < audioManager.audioQueue.count else { return }
        
        audioManager.playAudio(audioManager.audioQueue[currentIndex + 1])
    }
}

#Preview {
    AudioPlayerView()
        .environmentObject(AudioManager())
} 