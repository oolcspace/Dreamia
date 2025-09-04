import SwiftUI
import PhotosUI
// import AVFoundation // 不再需要真实的AVFoundation，注释或删除此行

struct JournalEditView: View {
    @ObservedObject var dreamManager: DreamManager
    @State private var blocks: [JournalBlock] = []
    @State private var selectedPhotosPickerItems: [PhotosPickerItem] = [] // 用于PhotosPicker选择图片
    @Environment(\.dismiss) private var dismiss
    
    // 模拟语音录制相关
    @State private var isRecording = false           // 标记是否正在"录音"（模拟）
    @State private var showRecordingHint = false     // 控制"正在讲话"提示的显示
    @State private var playingSimulatedAudioId: UUID? = nil // 标记当前正在"播放"的模拟音频ID
    
    let existingDream: DreamEntry?
    let onStartAnimation: () -> Void // 新增：开始动画回调
    let onSaveComplete: (DreamEntry) -> Void // 保存完成回调，现在传递 DreamEntry
    
    init(dreamManager: DreamManager, existingDream: DreamEntry?, onStartAnimation: @escaping () -> Void = {}, onSaveComplete: @escaping (DreamEntry) -> Void = { _ in }) {
        self.dreamManager = dreamManager
        self.existingDream = existingDream
        self.onStartAnimation = onStartAnimation
        self.onSaveComplete = onSaveComplete
        
        if let dream = existingDream {
            _blocks = State(initialValue: dream.blocks)
        } else {
            // 如果是新梦境，初始化一个空的文本块
            _blocks = State(initialValue: [.text(id: UUID(), content: "")])
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 顶部导航栏
                HStack {
                    Button("取消") {
                        dismiss()
                    }
                    .foregroundColor(.black)
                    
                    Spacer()
                    
                    Text("New Journal")
                        .font(.headline)
                        .fontWeight(.medium)
                    
                    Spacer()
                    
                    Button("Save") {
                        saveDream()
                    }
                    .foregroundColor(.black)
                    .fontWeight(.medium)
                }
                .padding()
                
                // 日期显示
                HStack {
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 8, height: 8)
                    
                    Text(getCurrentDateString())
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    Spacer()
                }
                .padding(.horizontal)
                
                // 内容编辑区域：遍历 blocks 数组，根据类型显示不同视图
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(blocks.indices, id: \.self) { index in
                            let block = blocks[index]
                            
                            switch block {
                            case .text(let id, _):
                                TextEditor(text: bindingForText(at: index))
                                    .font(.system(size: 16))
                                    .frame(minHeight: 25) // 调整最小高度为一行
                                    .background(Color.clear)
                                    .overlay(
                                        Group {
                                            if case .text(_, let content) = blocks[index], content.isEmpty {
                                                Text("Type out your dream...")
                                                    .foregroundColor(.gray.opacity(0.7))
                                                    .font(.system(size: 16))
                                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                                    .allowsHitTesting(false)
                                            }
                                        }
                                    )
                            case .simulatedAudio(let uuid):
                                SimulatedAudioView(isPlaying: playingSimulatedAudioId == uuid) {
                                    // 模拟播放/暂停
                                    if playingSimulatedAudioId == uuid {
                                        playingSimulatedAudioId = nil
                                        print("停止播放模拟音频：\(uuid.uuidString)")
                                    } else {
                                        playingSimulatedAudioId = uuid
                                        print("开始播放模拟音频：\(uuid.uuidString)")
                                        // 模拟播放结束后自动停止
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                            if playingSimulatedAudioId == uuid {
                                                playingSimulatedAudioId = nil
                                                print("模拟音频播放结束：\(uuid.uuidString)")
                                            }
                                        }
                                    }
                                } onDelete: {
                                    // 模拟删除
                                    if playingSimulatedAudioId == uuid {
                                        playingSimulatedAudioId = nil
                                    }
                                    blocks.remove(at: index)
                                    print("删除模拟音频：\(uuid.uuidString)")
                                }
                            case .imageRow(let id, let images): // 处理图片行
                                ImageRowView(images: images, blockId: id) { imageIdToDelete in
                                    // 删除单张图片逻辑
                                    if let blockIndex = blocks.firstIndex(where: { $0.id == id }) {
                                        if case .imageRow(let currentBlockId, var currentImages) = blocks[blockIndex] {
                                            currentImages.removeAll(where: { $0.id == imageIdToDelete })
                                            if currentImages.isEmpty {
                                                // 如果行变空，则删除整个行块
                                                blocks.remove(at: blockIndex)
                                            } else {
                                                blocks[blockIndex] = .imageRow(id: currentBlockId, images: currentImages)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        
                        // "正在讲话"提示
                        if showRecordingHint {
                            Text("正在讲话...")
                                .font(.caption)
                                .foregroundColor(.gray)
                                .padding(.vertical, 5)
                        }
                    }
                    .padding()
                }
                
                // 底部工具栏
                HStack(spacing: 30) {
                    // A 按钮 (保存)
                    Button(action: {
                        saveDream()
                    }) {
                        Image(systemName: "textformat")
                            .font(.system(size: 20))
                            .foregroundColor(.black)
                    }
                    
                    // 图片按钮
                    PhotosPicker(selection: $selectedPhotosPickerItems, maxSelectionCount: 10, matching: .images) {
                        Image(systemName: "photo")
                            .font(.system(size: 20))
                            .foregroundColor(.black)
                    }
                    
                    // 语音按钮 (长按开始模拟录制，松开结束并插入占位符)
                    Image(systemName: isRecording ? "mic.fill" : "mic")
                        .font(.system(size: 20))
                        .foregroundColor(isRecording ? .red : .black)
                        .gesture(
                            LongPressGesture(minimumDuration: 0.1)
                                .onChanged { value in // 按下时触发
                                    isRecording = true
                                    showRecordingHint = true
                                }
                                .onEnded { _ in // 松开时触发
                                    isRecording = false
                                    showRecordingHint = false
                                    
                                    // 插入模拟录音块
                                    blocks.append(.simulatedAudio(id: UUID()))
                                    // 插入一个新的空文本块在录音块之后
                                    blocks.append(.text(id: UUID(), content: ""))
                                    
                                    print("模拟录音结束，占位符和新文本框已插入")
                                }
                        )
                    
                    Spacer()
                }
                .padding()
                .background(Color(.systemGray6))
            }
        }
        .onChange(of: selectedPhotosPickerItems) {
            loadImages()
        }
    }
    
    // 辅助函数：为JournalBlock.text创建绑定
    private func bindingForText(at index: Int) -> Binding<String> {
        Binding<String>(
            get: {
                guard case let .text(_, content) = blocks[index] else { return "" }
                return content
            },
            set: { newContent in
                guard case let .text(id, _) = blocks[index] else { return }
                blocks[index] = .text(id: id, content: newContent)
            }
        )
    }
    
    private func getCurrentDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter.string(from: Date())
    }
    
    private func loadImages() {
        Task {
            for item in selectedPhotosPickerItems {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    let newImageData = ImageData(id: UUID(), data: data)
                    
                    var addedToExistingRow = false
                    if let lastBlockIndex = blocks.indices.last, case .imageRow(let rowId, var imagesInRow) = blocks[lastBlockIndex] {
                        if imagesInRow.count < 3 {
                            imagesInRow.append(newImageData)
                            blocks[lastBlockIndex] = .imageRow(id: rowId, images: imagesInRow)
                            addedToExistingRow = true
                        }
                    }
                    
                    if !addedToExistingRow {
                        blocks.append(.imageRow(id: UUID(), images: [newImageData]))
                    }
                    // 插入图片后，在末尾追加一个新的空文本块
                    blocks.append(.text(id: UUID(), content: ""))
                }
            }
            
            await MainActor.run {
                selectedPhotosPickerItems.removeAll()
            }
        }
    }
    
    private func saveDream() {
        let updatedBlocks = blocks
        if let existing = self.existingDream {
            var updatedDream = existing
            updatedDream.blocks = updatedBlocks
            self.dreamManager.updateDream(updatedDream)
            // 传入更新后的梦境到回调
            // self.onSaveComplete(updatedDream)
        } else {
            let newDream = DreamEntry(
                date: Date(),
                blocks: updatedBlocks
            )
            self.dreamManager.addDream(newDream)
            // 传入新创建的梦境到回调
            self.onSaveComplete(newDream)
        }         
        // 先关闭编辑页面
        dismiss()
        
        // 等待编辑页面关闭动画完成后再开始保存动画
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            // 开始保存动画
            self.onStartAnimation()
            
            // 执行保存操作

            // 添加延迟以展示动画效果，然后完成保存

        }
    }
}

// MARK: - 模拟音频附件视图

struct SimulatedAudioView: View {
    let isPlaying: Bool
    var onPlayPause: () -> Void
    var onDelete: () -> Void
    
    // 用于控制删除确认弹窗
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        HStack {
            Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                .font(.largeTitle)
                .foregroundColor(.blue)
                .onTapGesture(perform: onPlayPause) // 点击播放/暂停模拟音频
            
            Text("模拟录音")
                .font(.subheadline)
            
            Spacer()
            
            Button(action: { // 删除按钮
                showingDeleteConfirmation = true
            }) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.red)
                    .background(Color.white)
                    .clipShape(Circle())
            }
        }
        .padding(8)
        .background(Color(.systemGray5))
        .cornerRadius(8)
        .onLongPressGesture { // 长按显示删除确认
            showingDeleteConfirmation = true
        }
        .alert("删除录音", isPresented: $showingDeleteConfirmation) {
            Button("删除", role: .destructive) {
                onDelete()
            }
            Button("取消", role: .cancel) { }
        } message: {
            Text("确定要删除这段模拟录音吗？")
        }
    }
}

// MARK: - 图片行视图
struct ImageRowView: View {
    let images: [ImageData]
    let blockId: UUID // 传递块的ID，以便在删除图片时可以找到并更新父块
    var onDeleteImage: (UUID) -> Void // 接收要删除图片的ID
    
    // 适配屏幕宽度以计算图片大小
    private let imageWidth = (UIScreen.main.bounds.width - (16 * 2) - (8 * 2)) / 3 // 减去左右padding和中间spacing
    
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
            ForEach(images) { imageData in
                ZStack(alignment: .topTrailing) {
                    if let uiImage = UIImage(data: imageData.data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: imageWidth, height: imageWidth) // 确保图片是正方形或近似正方形
                            .clipped()
                            .cornerRadius(8)
                    }
                    
                    Button(action: {
                        onDeleteImage(imageData.id) // 传递要删除的图片ID
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white)
                            .background(Color.black.opacity(0.6))
                            .clipShape(Circle())
                    }
                    .padding(4)
                }
            }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    JournalEditView(dreamManager: DreamManager(), existingDream: nil)
} 