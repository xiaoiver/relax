import Foundation
import UIKit

// 冥想环境枚举
enum MeditationEnvironment: String, CaseIterable {
    case office = "办公室"
    case home = "家中"
    case outdoor = "户外"
    case custom = "自定义"
    
    var icon: String {
        switch self {
        case .office:
            return "building.2"
        case .home:
            return "house"
        case .outdoor:
            return "leaf"
        case .custom:
            return "camera"
        }
    }
}

// 音色选择枚举
enum VoiceType: String, CaseIterable {
    case gentle = "温柔女声"
    case calm = "沉稳男声"
    case nature = "自然音调"
    case deep = "深沉低音"
    
    var description: String {
        switch self {
        case .gentle:
            return "温柔舒缓的女性声音"
        case .calm:
            return "平静稳重的男性声音"
        case .nature:
            return "接近自然的中性声音"
        case .deep:
            return "深沉有磁性的低音"
        }
    }
}

// 冥想时长枚举
enum MeditationDuration: Int, CaseIterable {
    case oneMinute = 1
    case threeMinutes = 3
    case fiveMinutes = 5
    
    var displayText: String {
        return "\(self.rawValue)分钟"
    }
    
    var seconds: TimeInterval {
        return TimeInterval(self.rawValue * 60)
    }
}

// 冥想配置模型
struct MeditationConfig {
    var environment: MeditationEnvironment = .home
    var voiceType: VoiceType = .gentle
    var duration: MeditationDuration = .threeMinutes
    var customImage: UIImage?
    var isGenerating: Bool = false
}

// 音频项模型
struct AudioItem: Identifiable {
    let id = UUID()
    let title: String
    let duration: TimeInterval
    let url: URL?
    let config: MeditationConfig
    let createdAt: Date
    
    var durationText: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
} 