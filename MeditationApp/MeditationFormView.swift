import SwiftUI
import PhotosUI

struct MeditationFormView: View {
    @State private var config = MeditationConfig()
    @State private var showingImagePicker = false
    @State private var showingCamera = false
    @State private var selectedPhoto: PhotosPickerItem?
    @EnvironmentObject var audioManager: AudioManager
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // 标题
                    VStack(spacing: 8) {
                        Image(systemName: "leaf.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.green)
                        
                        Text("创建专属冥想")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("根据您的需求定制个性化冥想音频")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    
                    // 环境选择
                    environmentSection
                    
                    // 音色选择
                    voiceTypeSection
                    
                    // 时长选择
                    durationSection
                    
                    // 生成按钮
                    generateButton
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100) // 为底部播放器留出空间
            }
            .navigationBarHidden(true)
        }
        .photosPicker(isPresented: $showingImagePicker, selection: $selectedPhoto, matching: .images)
        .fullScreenCover(isPresented: $showingCamera) {
            CameraView { image in
                config.customImage = image
                config.environment = .custom
            }
        }
        .onChange(of: selectedPhoto) { newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    config.customImage = image
                    config.environment = .custom
                }
            }
        }
    }
    
    private var environmentSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("选择冥想环境")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ForEach(MeditationEnvironment.allCases, id: \.self) { environment in
                    EnvironmentCard(
                        environment: environment,
                        isSelected: config.environment == environment,
                        customImage: config.customImage
                    ) {
                        if environment == .custom {
                            showImagePickerOptions()
                        } else {
                            config.environment = environment
                            config.customImage = nil
                        }
                    }
                }
            }
        }
    }
    
    private var voiceTypeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("选择音色")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 8) {
                ForEach(VoiceType.allCases, id: \.self) { voiceType in
                    VoiceTypeRow(
                        voiceType: voiceType,
                        isSelected: config.voiceType == voiceType
                    ) {
                        config.voiceType = voiceType
                    }
                }
            }
        }
    }
    
    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("选择时长")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 12) {
                ForEach(MeditationDuration.allCases, id: \.self) { duration in
                    DurationButton(
                        duration: duration,
                        isSelected: config.duration == duration
                    ) {
                        config.duration = duration
                    }
                }
            }
        }
    }
    
    private var generateButton: some View {
        Button(action: {
            audioManager.generateMeditationAudio(config: config)
        }) {
            HStack {
                if audioManager.isGenerating {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                    Text("生成中...")
                } else {
                    Image(systemName: "waveform.circle.fill")
                    Text("生成冥想音频")
                }
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                LinearGradient(
                    colors: [.blue, .purple],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
        }
        .disabled(audioManager.isGenerating)
        .padding(.top, 8)
    }
    
    private func showImagePickerOptions() {
        let alert = UIAlertController(title: "选择照片", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "拍照", style: .default) { _ in
            showingCamera = true
        })
        
        alert.addAction(UIAlertAction(title: "从相册选择", style: .default) { _ in
            showingImagePicker = true
        })
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController?.present(alert, animated: true)
        }
    }
}

struct EnvironmentCard: View {
    let environment: MeditationEnvironment
    let isSelected: Bool
    let customImage: UIImage?
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? Color.blue.opacity(0.1) : Color.gray.opacity(0.1))
                        .frame(height: 80)
                    
                    if environment == .custom, let image = customImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 80)
                            .clipped()
                            .cornerRadius(12)
                    } else {
                        Image(systemName: environment.icon)
                            .font(.system(size: 32))
                            .foregroundColor(isSelected ? .blue : .gray)
                    }
                }
                
                Text(environment.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .blue : .primary)
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
        )
    }
}

struct VoiceTypeRow: View {
    let voiceType: VoiceType
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(voiceType.rawValue)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text(voiceType.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(isSelected ? Color.blue.opacity(0.1) : Color.gray.opacity(0.05))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 1)
            )
        }
    }
}

struct DurationButton: View {
    let duration: MeditationDuration
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text(duration.displayText)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : .primary)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(isSelected ? Color.blue : Color.gray.opacity(0.1))
                .cornerRadius(12)
        }
    }
}

struct CameraView: UIViewControllerRepresentable {
    let onImageCaptured: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraView
        
        init(_ parent: CameraView) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.editedImage] as? UIImage ?? info[.originalImage] as? UIImage {
                parent.onImageCaptured(image)
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

#Preview {
    MeditationFormView()
        .environmentObject(AudioManager())
} 