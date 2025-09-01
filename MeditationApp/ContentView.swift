import SwiftUI

struct ContentView: View {
    @EnvironmentObject var audioManager: AudioManager
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // 主内容区域
            MeditationFormView()
            
            // 底部播放器
            AudioPlayerView()
                .animation(.spring(), value: audioManager.currentAudio != nil)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}

#Preview {
    ContentView()
        .environmentObject(AudioManager())
} 