//
//  ContentView.swift
//  Dreamia
//
//  Created by Yepei Wang on 6/30/25.
//

import SwiftUI




// 自定义书签形状
struct CustomBookmarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let totalWidth = rect.width // 这是BookmarkStickyNoteView的frame宽度 (例如 140)
        let totalHeight = rect.height
        
        // 我们希望矩形主体的原始宽度保持不变 (例如 80)
        let desiredBodyWidth: CGFloat = 80.0 
        // 计算矩形主体在总宽度中居中的起始X坐标
        let xOffset = (totalWidth - desiredBodyWidth) / 2.0 
        
        // 矩形主体的高度，例如占总高度的 50%
        let mainBodyHeight = totalHeight * 0.5 
        
        // 绘制矩形主体
        // 矩形的x范围现在是 xOffset 到 xOffset + desiredBodyWidth
        path.addRect(CGRect(x: xOffset, y: 0, width: desiredBodyWidth, height: mainBodyHeight)) 
        
        // 三个圆形的参数
        // 增加圆形半径，使其更大且重叠更多，基于期望的主体宽度计算半径
        let circleRadius = desiredBodyWidth * 0.4
        
        // 圆心Y坐标：使其与矩形底部边缘对齐
        let circleCenterY = mainBodyHeight 
        
        // 左下角圆形
        // 圆心精确地在矩形左下角顶点 (xOffset, mainBodyHeight)
        let leftCircleCenter = CGPoint(x: xOffset, y: circleCenterY)
        let leftCirclePath = Path(ellipseIn: CGRect(
            x: leftCircleCenter.x - circleRadius, 
            y: leftCircleCenter.y - circleRadius, 
            width: circleRadius * 2,
            height: circleRadius * 2
        ))
        path.addPath(leftCirclePath) 
        
        // 中间圆形
        // 圆心在矩形底部中心 (xOffset + desiredBodyWidth/2, mainBodyHeight)
        let centerCircleCenter = CGPoint(x: xOffset + desiredBodyWidth / 2.0, y: circleCenterY + circleRadius * 0.8)
        let centerCirclePath = Path(ellipseIn: CGRect(
            x: centerCircleCenter.x - circleRadius,
            y: centerCircleCenter.y - circleRadius,
            width: circleRadius * 2,
            height: circleRadius * 2
        ))
        path.addPath(centerCirclePath) 
        
        // 右下角圆形
        // 圆心精确地在矩形右下角顶点 (xOffset + desiredBodyWidth, mainBodyHeight)
        let rightCircleCenter = CGPoint(x: xOffset + desiredBodyWidth, y: circleCenterY)
        let rightCirclePath = Path(ellipseIn: CGRect(
            x: rightCircleCenter.x - circleRadius,
            y: rightCircleCenter.y - circleRadius,
            width: circleRadius * 2,
            height: circleRadius * 2
        ))
        path.addPath(rightCirclePath) 
        
        return path 
    }
}

// 新的书签签纸视图
struct BookmarkStickyNoteView: View {
    let offset: CGFloat
    
    var body: some View {
        VStack(spacing: 0) {
            CustomBookmarkShape()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.pink.opacity(0.8), Color.purple.opacity(0.9)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 180, height: 250)
                .overlay(
                    VStack(spacing: 2) {
                        // 从上往下的垂直文字："今日运势"
                        VStack(spacing: 1) {
                            Text("今")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.yellow)
                            Text("日")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.yellow)
                            Text("运")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.yellow)
                            Text("势")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.yellow)
                        }
                        .padding(.top, 15) // 确保文字在可见区域
                        
                        Spacer()
                        
                        // 底部装饰
                        Text("🌙")
                            .font(.system(size: 14))
                            .padding(.bottom, 30)
                    }
                )
                .shadow(color: .black.opacity(0.3), radius: 4, x: 1, y: 2)
        }
        .scaleEffect(1 + Double(offset) / 1000)
    }
}

// 梦境分析相关数据模型
struct DreamKeyword: Identifiable {
    let id = UUID()
    let text: String
    let color: Color
}

struct DreamQuestion: Identifiable {
    let id = UUID()
    let question: String
    let options: [String]
}

struct DreamAnalysisResult {
    let title: String
    let description: String
    let insights: [String]
    let recommendations: [String]
}

// 梦境分析管理器
class DreamAnalysisManager: ObservableObject {
    @Published var keywords: [DreamKeyword] = []
    @Published var questions: [DreamQuestion] = []
    @Published var currentQuestionIndex = 0
    @Published var answers: [String] = []
    @Published var analysisResult: DreamAnalysisResult?
    @Published var isLoading = false
    
    func startAnalysis(dreamEntry: DreamEntry) {
        isLoading = true
        
        // 模拟发送梦境数据到后端并获取关键词
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            // 使用fake数据
            self.keywords = [
                DreamKeyword(text: "飞翔", color: .blue),
                DreamKeyword(text: "神秘", color: .purple),
                DreamKeyword(text: "光芒", color: .yellow)
            ]
            
            // 获取问题
            self.questions = [
                DreamQuestion(question: "在梦中，你感受到的最强烈的情感是什么？", 
                            options: ["快乐", "恐惧", "好奇", "平静"]),
                DreamQuestion(question: "梦境中的环境让你联想到什么？", 
                            options: ["童年回忆", "未来愿景", "内心恐惧", "潜在渴望"]),
                DreamQuestion(question: "你认为这个梦境想要传达什么信息？", 
                            options: ["需要改变", "内心平衡", "追求自由", "寻找答案"])
            ]
            
            self.currentQuestionIndex = 0
            self.answers = []
            self.isLoading = false
        }
    }
    
    func answerQuestion(_ answer: String) {
        answers.append(answer)
        currentQuestionIndex += 1
        
        if currentQuestionIndex >= questions.count {
            // 所有问题回答完毕，生成分析结果
            generateAnalysisResult()
        }
    }
    
    private func generateAnalysisResult() {
        isLoading = true
        
        // 模拟后端分析
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.analysisResult = DreamAnalysisResult(
                title: "梦境解析：探索内心的飞翔之旅",
                description: "您的梦境反映了对自由和探索的深层渴望。飞翔象征着突破束缚的愿望，而神秘元素暗示着您对未知世界的好奇心。",
                insights: [
                    "您正处于人生的转折点，渴望新的开始",
                    "内心对创造性表达有强烈需求",
                    "需要更多的个人空间和自主权"
                ],
                recommendations: [
                    "尝试新的创意活动，如绘画或写作",
                    "为自己安排一次独自旅行",
                    "考虑学习新技能或爱好"
                ]
            )
            self.isLoading = false
        }
    }
    
    func reset() {
        keywords = []
        questions = []
        currentQuestionIndex = 0
        answers = []
        analysisResult = nil
        isLoading = false
    }
}

struct ContentView: View {
    @StateObject private var dreamManager = DreamManager()
    @StateObject private var fortuneManager = FortuneManager() // 新增：添加 FortuneManager 实例
    @State private var showingJournalView = false
    @State private var showingMagicView = false // 恢复：黄色标签连接到MagicWorldView
    @State private var showingDreamAnalysis = false // 新增：书签连接到梦境分析
    @State private var noteOffset: CGFloat = 0
    @State private var isDragging = false
    
    // 新增：第二个签纸的状态
    @State private var bookmarkOffset: CGFloat = 0
    @State private var isBookmarkDragging = false
    
    // 新增：添加梦境动画状态
    @State private var isAddingDream = false
    @State private var animatingDreamEntry: DreamEntry? = nil // 新增：用于飞卡动画的梦境
    @State private var documentBoxFrame: CGRect = .zero // 新增：存储 DocumentBoxView 的 frame
    
    // 新增：飞卡动画状态
    @State private var showAnimatingCard: Bool = false
    @State private var animatingCardOffset: CGSize = .zero
    @State private var animatingCardScale: Double = 1.0
    @State private var animatingCardOpacity: Double = 1.0
    @State private var animatingCardRotation: Double = 0.0 // 新增：控制卡片旋转角度
    @State private var showingDreamCardsDisplay: Bool = false // 新增：控制梦境卡片展示视图的显示
    
    // 新增：Tell Fortune 相关状态
    @State private var showingTellFortune: Bool = false
    @State private var fortuneOffset: CGFloat = 0
    @State private var isDraggingFortune = false
    
    private let noteThreshold: CGFloat = 100 // 拖拽阈值
    private let fortuneThreshold: CGFloat = 80 // 抽签拖拽阈值

    var body: some View {
        NavigationView {
            ZStack {
                // 主界面内容
                VStack(spacing: 20) {
                    // 状态栏和标题
                    HStack {
                        Spacer()
                        Text("Home")
                            .font(.headline)
                            .fontWeight(.medium)
                        Spacer()
                    }
                    .padding(.top, 10)
                    
                    Text("Pull down to enter your magic world")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .padding(.top, 5)
                    
                    Spacer()
                    
                    // 3D盒子效果区域
                    VStack {
                        DocumentBoxView(
                            dreams: dreamManager.dreams,
                            isAddingDream: isAddingDream,
                            animatingDream: showAnimatingCard ? animatingDreamEntry : nil, // 传递动画梦境
                            animatingCardOffset: animatingCardOffset, // 传递动画状态
                            animatingCardScale: animatingCardScale,
                            animatingCardOpacity: animatingCardOpacity,
                            animatingCardRotation: animatingCardRotation
                        )
                        .onTapGesture {
                            // 点击盒子时显示梦境卡片展示视图
                            showingDreamCardsDisplay = true
                        }
                    }
                    .padding(.horizontal, 40)
                    .background(
                        GeometryReader {
                            proxy in
                            Color.clear.preference(key: DocumentBoxFramePreferenceKey.self, value: proxy.frame(in: .global))
                        }
                    )
                    
                    Spacer()
                    
                    // New Journal 按钮
                    Button(action: {
                        showingJournalView = true
                    }) {
                        Text("+ New Journal")
                            .foregroundColor(.white)
                            .font(.system(size: 16, weight: .medium))
                            .frame(width: 140, height: 40)
                            .background(Color.black)
                            .cornerRadius(20)
                    }
                    .padding(.bottom, 30)
                    
                    // 底部导航栏
                    HStack {
                        NavigationButton(title: "COLLECTION", isSelected: false)
                        Spacer()
                        NavigationButton(title: "HOME", isSelected: true)
                        Spacer()
                        NavigationButton(title: "COMMUNITY", isSelected: false)
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 20)
                }
                .background(Color(.systemGray6))
                .offset(y: fortuneOffset) // 新增：添加下拉偏移
                .gesture(
                    // 新增：添加下拉手势检测
                    DragGesture()
                        .onChanged { value in
                            if value.translation.height > 0 && value.location.y < 200 { // 只在屏幕上方区域响应下拉
                                isDraggingFortune = true
                                fortuneOffset = value.translation.height
                            }
                        }
                        .onEnded { value in
                            isDraggingFortune = false
                            
                            if fortuneOffset > fortuneThreshold {
                                // 达到阈值，进入抽签流程
                                showingTellFortune = true
                                fortuneOffset = 0
                            } else {
                                // 未达到阈值，回弹
                                withAnimation(.spring()) {
                                    fortuneOffset = 0
                                }
                            }
                        }
                )
                
                // 原有的签纸视图 - 只在有梦境时显示
                // if !dreamManager.dreams.isEmpty {
                //     VStack {
                //         StickyNoteView(offset: noteOffset)
                //             .offset(y: noteOffset)
                //             .gesture(
                //                 DragGesture()
                //                     .onChanged { value in
                //                         isDragging = true
                //                         // 只允许向下拖拽
                //                         if value.translation.height > 0 {
                //                             noteOffset = value.translation.height
                //                         }
                //                     }
                //                     .onEnded { value in
                //                         isDragging = false
                                        
                //                         if noteOffset > noteThreshold {
                //                             // 达到阈值，进入魔法世界
                //                             showingMagicView = true
                //                             noteOffset = 0
                //                         } else {
                //                             // 未达到阈值，回弹
                //                             withAnimation(.spring()) {
                //                                 noteOffset = 0
                //                             }
                //                         }
                //                     }
                //             )
                        
                //         Spacer()
                //     }
                // }
                
                // // 新的书签签纸视图 - 放置在右上角，部分隐藏在屏幕外
                // VStack {
                //     HStack {
                //         Spacer()
                //         BookmarkStickyNoteView(offset: bookmarkOffset)
                //             .offset(y: -140 + bookmarkOffset) // 调整初始位置，让"今日运势"完全显示
                //             .gesture(
                //                 DragGesture()
                //                     .onChanged { value in
                //                         isBookmarkDragging = true
                //                         // 只允许向下拖拽，限制拖拽范围
                //                         // 确保即使拉到最大距离，书签底部仍有部分隐藏
                //                         let maxPullDistance: CGFloat = 80 // 最大下拉距离
                //                         let newOffset = max(0, min(maxPullDistance, value.translation.height))
                //                         bookmarkOffset = newOffset
                //                     }
                //                     .onEnded { value in
                //                         isBookmarkDragging = false
                                        
                //                         if bookmarkOffset > 50 { // 降低触发阈值
                //                             // 达到阈值，进入梦境分析
                //                             showingDreamAnalysis = true
                //                             // 回到初始位置
                //                             withAnimation(.spring()) {
                //                                 bookmarkOffset = 0
                //                             }
                //                         } else {
                //                             // 未达到阈值，回弹到初始位置
                //                             withAnimation(.spring()) {
                //                                 bookmarkOffset = 0
                //                             }
                //                         }
                //                     }
                //             )
                //             .padding(.trailing, 10) // 减少右边距，让书签更贴近边缘
                //     }
                    
                //     Spacer()
                // }

                // 新增：飞卡动画的卡片 - 现在位于盒子挡板的后面
                // if showAnimatingCard, let dream = animatingDreamEntry {
                //     DreamCardView(dream: dream, isTop: true)
                //         .frame(width: 250, height: 180) // 保持与实际卡片相同的尺寸
                //         .offset(animatingCardOffset)
                //         .scaleEffect(animatingCardScale)
                //         .opacity(animatingCardOpacity)
                //         .rotationEffect(.degrees(animatingCardRotation)) // 应用旋转效果
                //         .zIndex(1) // 降低层级，使其位于盒子挡板后面
                // }
            }
        .sheet(isPresented: $showingJournalView) {
            JournalEditView(
                dreamManager: dreamManager,
                existingDream: nil,
                onStartAnimation: {
                    // 开始保存动画
                    isAddingDream = true
                },
                onSaveComplete: { savedDream in // 接收保存的梦境
                    // 保存完成后停止 JournalEditView 中的动画
                    isAddingDream = false

                    // 开始飞卡动画
                    self.animatingDreamEntry = savedDream
                    self.showAnimatingCard = true

                    // 获取屏幕宽度和高度，让卡片从屏幕外面开始
                    let screenWidth = UIScreen.main.bounds.width
                    let screenHeight = UIScreen.main.bounds.height
                    
                    // 初始位置设定在屏幕右上角外面很远的地方
                    self.animatingCardOffset = CGSize(
                        width: screenWidth / 2 + 300,  // 从屏幕右侧外300点开始
                        height: -screenHeight / 2 - 200  // 从屏幕上方外200点开始
                    )
                    self.animatingCardScale = 0.2 // 最开始很小，增强远距离效果
                    self.animatingCardOpacity = 0.8 // 稍微透明，模拟远距离效果
                    self.animatingCardRotation = -90.0 // 初始旋转-90度，更夸张的角度

                    withAnimation(.spring(response: 1.2, dampingFraction: 0.9)) { // 稍微延长动画时间
                        // 目标位置：第一张卡片的位置
                        self.animatingCardOffset = CGSize(width: 0, height: -30) // 对应第一张卡片的偏移
                        self.animatingCardScale = 1.0 // 最终尺寸恢复正常
                        self.animatingCardOpacity = 1.0 // 最终完全不透明
                        self.animatingCardRotation = 0.0 // 旋转到0度，变为正向
                    }

                    // 动画完成后的处理
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // 延长到1.2s匹配动画时长
                        // 隐藏飞卡动画
                        self.showAnimatingCard = false
                        self.animatingDreamEntry = nil
                        // 重置动画状态
                        self.animatingCardOffset = .zero
                        self.animatingCardScale = 1.0
                        self.animatingCardOpacity = 1.0
                        self.animatingCardRotation = 0.0
                    }
                }
            )
        }
//            JournalEditView(
//                dreamManager: dreamManager,
//                existingDream: nil,
//                onStartAnimation: {
//                    // 开始保存动画
//                    isAddingDream = true
//                },
//                onSaveComplete: { savedDream in // 接收保存的梦境
//                    // 保存完成后停止 JournalEditView 中的动画
//                    isAddingDream = false
//
//                    // 开始飞卡动画
//                    self.animatingDreamEntry = savedDream
//                    self.showAnimatingCard = true
//
//                    // 初始位置设定在屏幕右侧之外，并保持较小尺寸和不透明度
//                    self.animatingCardOffset = CGSize(width: UIScreen.main.bounds.width / 2 + 200, height: 0) // 从屏幕右侧外200点开始，垂直居中
//                    self.animatingCardScale = 0.3 // 最开始比较小
//                    self.animatingCardOpacity = 1.0 // 保持不透明
//                    self.animatingCardRotation = -60.0 // 初始旋转-60度
//
//                    withAnimation(.spring(response: 1.0, dampingFraction: 1.0)) { // 调整动画参数以适应新的运动轨迹
//                        // 目标位置：第一张卡片的位置，稍微向上偏移以与第一张卡片重叠
//                        self.animatingCardOffset = CGSize(width: 0, height: -30) // 对应第一张卡片的偏移
//                        self.animatingCardScale = 1.0 // 最终尺寸恢复正常
//                        self.animatingCardRotation = 0.0 // 旋转到0度，变为正向
//                    }
//
//                    // 动画完成后的处理
//                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { // 动画时长1.0s
//                        // 隐藏飞卡动画
//                        self.showAnimatingCard = false
//                        self.animatingDreamEntry = nil
//                        // 重置动画状态
//                        self.animatingCardOffset = .zero
//                        self.animatingCardScale = 1.0
//                        self.animatingCardOpacity = 1.0
//                        self.animatingCardRotation = 0.0
//                    }
//                }
//            )
        }
        .sheet(isPresented: $showingMagicView) {
            if let latestDream = dreamManager.getLatestDream() {
                MagicWorldView(dreamEntry: latestDream)
            } else {
                Text("No dreams to explore!")
                    .foregroundColor(.white)
                    .background(Color.black)
            }
        }
        .sheet(isPresented: $showingDreamAnalysis) {
            if let latestDream = dreamManager.getLatestDream() {
                DreamAnalysisView(dreamEntry: latestDream)
            } else {
                Text("No dreams to analyze!")
                    .foregroundColor(.white)
                    .background(Color.black)
            }
        }
        .sheet(isPresented: $showingDreamCardsDisplay) {
            DreamCardsDisplayView(dreams: dreamManager.dreams)
        }
        .fullScreenCover(isPresented: $showingTellFortune) {
            TellFortuneView(dreams: dreamManager.dreams, fortuneManager: fortuneManager)
        }
        .onPreferenceChange(DocumentBoxFramePreferenceKey.self) { frame in
            self.documentBoxFrame = frame
        }
    }
}

// 新增：梦境卡片展示视图
struct DreamCardsDisplayView: View {
    let dreams: [DreamEntry]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 16),
                    GridItem(.flexible(), spacing: 16)
                ], spacing: 20) {
                    ForEach(dreams) { dream in
                        DreamCardView(dream: dream, isTop: true)
                            .scaleEffect(0.8) // 稍微缩小以适应网格布局
                    }
                }
                .padding()
            }
            .navigationTitle("Dream Archive")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// 新增：Preference Key 用于获取 DocumentBoxView 的 frame
struct DocumentBoxFramePreferenceKey: PreferenceKey {
    static var defaultValue: CGRect = .zero
    
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        value = nextValue()
    }
}

// 3D盒子视图 - 修改后支持动画卡片
struct DocumentBoxView: View {
    let dreams: [DreamEntry]
    let isAddingDream: Bool
    let animatingDream: DreamEntry? // 新增：动画中的梦境
    let animatingCardOffset: CGSize // 新增：动画卡片偏移
    let animatingCardScale: Double // 新增：动画卡片缩放
    let animatingCardOpacity: Double // 新增：动画卡片透明度
    let animatingCardRotation: Double // 新增：动画卡片旋转
    
    var body: some View {
        ZStack {
            // 梯形顶部（最后面）
            TrapezoidShape()
                .fill(Color.black.opacity(0.6))
                .frame(height: 30)
                .offset(y: -60)
            
            // 动画卡片 - 位于盒子内部，在挡板后面
            if let animatingDream = animatingDream {
                DreamCardView(dream: animatingDream, isTop: true)
                    .frame(width: 250, height: 180)
                    .offset(animatingCardOffset)
                    .scaleEffect(animatingCardScale)
                    .opacity(animatingCardOpacity)
                    .rotationEffect(.degrees(animatingCardRotation))
                    .zIndex(1) // 位于挡板后面
            }
            
            // 梦境卡片 - 在盒子前面板之前渲染
            if !dreams.isEmpty {
                ZStack {
                    // 最多显示3张卡片
                    ForEach(Array(dreams.prefix(3).enumerated().reversed()), id: \.element.id) { index, dream in
                        DreamCardView(dream: dream, isTop: index == 0)
                            .offset(y: CGFloat(index * -25) - 30) // 增加间距，让卡片更明显分离
                            .opacity(
                                // 如果是第一张卡片且有动画卡片在显示，则透明；否则按原逻辑
                                index == 0 && animatingDream != nil ? 0.0 : (index == 0 ? 1.0 : 0.9 - Double(index) * 0.1)
                            )
                            .scaleEffect(x: 1.0 - Double(index) * 0.08, y: 1.0 - Double(index) * 0.04) // 增加大小差异
                            .zIndex(Double(3 - index)) // 控制层级
                    }
                }
            } else {
                Text("No dreams yet...")
                    .foregroundColor(.white.opacity(0.7))
                    .font(.system(size: 16))
            }
            
            // 方形前面（最前面）- 完全不透明，遮挡卡片的下半部分
            BoxFrontShape()
                .fill(Color.black)
                .frame(height: 120) // 降低前面的高度
                .offset(y: 15) // 调整位置，让它与梯形相接
                .zIndex(10) // 确保挡板在所有卡片的前面
        }
        .frame(height: 240)
    }
}

// 盒子前面形状（上面平整，下面圆角）
struct BoxFrontShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // 从左下角开始（圆角）
        path.move(to: CGPoint(x: 10, y: height))
        
        // 左下圆角
        path.addQuadCurve(to: CGPoint(x: 0, y: height - 10), 
                         control: CGPoint(x: 0, y: height))
        
        // 左边直线到上方
        path.addLine(to: CGPoint(x: 0, y: 0))
        
        // 上边平整
        path.addLine(to: CGPoint(x: width, y: 0))
        
        // 右边直线到下方
        path.addLine(to: CGPoint(x: width, y: height - 10))
        
        // 右下圆角
        path.addQuadCurve(to: CGPoint(x: width - 10, y: height), 
                         control: CGPoint(x: width, y: height))
        
        // 底边
        path.addLine(to: CGPoint(x: 10, y: height))
        
        return path
    }
}

// 梯形形状（盒子顶部）
struct TrapezoidShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        let inset: CGFloat = 40
        
        // 梯形四个点
        path.move(to: CGPoint(x: inset, y: 0))           // 左上
        path.addLine(to: CGPoint(x: width - inset, y: 0)) // 右上
        path.addLine(to: CGPoint(x: width, y: height))    // 右下
        path.addLine(to: CGPoint(x: 0, y: height))        // 左下
        path.closeSubpath()
        
        return path
    }
}

// 文档卡片组视图
struct DocumentCardsView: View {
    let dreams: [DreamEntry]
    
    var body: some View {
        ZStack {
            // 最多显示3张卡片
            ForEach(Array(dreams.prefix(3).enumerated().reversed()), id: \.element.id) { index, dream in
                DreamCardView(dream: dream, isTop: index == 0)
                    .offset(y: CGFloat(index * -20) - 40) // 后面的卡片位置更高，整体向上移动
                    .opacity(index == 0 ? 1.0 : 0.8 - Double(index) * 0.1)
                    .scaleEffect(1.0 - Double(index) * 0.03) // 后面的卡片稍微小一点
                    .zIndex(Double(3 - index)) // 控制层级
            }
        }
        .clipped() // 裁剪超出盒子的部分
    }
}

struct DreamCardView: View {
    let dream: DreamEntry
    let isTop: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            // 左侧：圆孔 + 日期 + 内容
            VStack(alignment: .leading, spacing: 0) {
                // 顶部：圆孔和日期
                HStack(alignment: .center, spacing: 12) {
                    Circle()
                        .fill(Color.black)
                        .frame(width: 16, height: 16)
                    
                    Text(dream.dateString)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.black.opacity(0.8))
                    
                    Spacer()
                }
                .padding(.top, 16)
                .padding(.bottom, 12)
                .padding(.leading, 16)
                .padding(.trailing, 4) // 减少右边距，给内容更多空间
                
                // 内容区域 - 扩展到接近分隔线
                VStack(alignment: .leading, spacing: 8) {
                    if let firstText = dream.firstTextContent, !firstText.isEmpty {
                        Text(isTop ? firstText : String(firstText.prefix(80)) + (firstText.count > 80 ? "..." : ""))
                            .font(.system(size: isTop ? 13 : 11))
                            .foregroundColor(.black.opacity(0.8))
                            .lineLimit(isTop ? 5 : 3)
                            .multilineTextAlignment(.leading)
                    } else {
                        Text("梦境记录")
                            .font(.system(size: 11))
                            .foregroundColor(.black.opacity(0.5))
                            .italic()
                    }
                    
                    Spacer()
                }
                .padding(.leading, 16)
                .padding(.trailing, 4) // 减少右边距，让内容延伸到接近分隔线
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            
            // 垂直分隔线
            Rectangle()
                .fill(Color.black.opacity(0.2))
                .frame(width: 1)
                .padding(.vertical, 12)
            
            // 右侧：Archive 编号
            VStack(spacing: -4) { // 更紧凑的间距
                if let entryNumber = dream.entryNumber {
                    // Archive 每个字母旋转90度垂直排列
                    VStack(spacing: -5) { // 更紧凑
                        ForEach(Array("Archive"), id: \.self) { char in
                            Text(String(char))
                                .font(.system(size: 9, weight: .bold)) // 稍微大一点
                                .foregroundColor(.black.opacity(0.9)) // 更黑
                                .rotationEffect(.degrees(90))
                        }
                    }
                    
                    // 编号每个数字旋转90度垂直排列
                    VStack(spacing: -3) { // 更紧凑
                        ForEach(Array(String(format: "%03d", entryNumber)), id: \.self) { char in
                            Text(String(char))
                                .font(.system(size: 9, weight: .bold)) // 稍微大一点
                                .foregroundColor(.black.opacity(0.9)) // 更黑
                                .rotationEffect(.degrees(90))
                        }
                    }
                    .padding(.top, -1) // 减少与Archive的间距
                }
            }
            .frame(width: 28) // 增加宽度确保完全露出
            .padding(.top, 16)
            .padding(.trailing, 8)
            .padding(.leading, 8)
        }
        .frame(width: 270, height: 200)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.black.opacity(0.1), lineWidth: 1)
        )
        .cornerRadius(8)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}
// 底部导航按钮
struct NavigationButton: View {
    let title: String
    let isSelected: Bool
    
    var body: some View {
        Text(title)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(isSelected ? .black : .gray)
    }
}

#Preview {
    ContentView()
}

// 签纸视图
struct StickyNoteView: View {
    let offset: CGFloat
    
    var body: some View {
        VStack(spacing: 0) {
            // 签纸主体
            RoundedRectangle(cornerRadius: 0)
                .fill(Color.yellow.opacity(0.9))
                .frame(width: 120, height: 80)
                .overlay(
                    VStack {
                        Text("✨")
                            .font(.system(size: 20))
                        Text("Magic")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.black)
                        Text("World")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.black)
                    }
                )
                .shadow(color: .black.opacity(0.2), radius: 5, x: 2, y: 2)
            
            // 签纸顶部的"胶带"效果
            Rectangle()
                .fill(Color.white.opacity(0.7))
                .frame(width: 40, height: 8)
                .overlay(
                    Rectangle()
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
        }
        .scaleEffect(1 + Double(offset) / 500) // 随拖拽距离轻微放大
        .rotationEffect(.degrees(Double(offset) / 50)) // 随拖拽轻微旋转
    }
}
// 后端生成的内容块类型
enum GeneratedContentBlock: Identifiable, Codable {
    case text(id: UUID, content: String)
    case image(id: UUID, imageUrl: String)
    case audio(id: UUID, audioUrl: String)
    case video(id: UUID, videoUrl: String)
    
    var id: UUID {
        switch self {
        case .text(let id, _): return id
        case .image(let id, _): return id
        case .audio(let id, _): return id
        case .video(let id, _): return id
        }
    }
}

// 魔法世界视图
struct MagicWorldView: View {
    let dreamEntry: DreamEntry
    @Environment(\.dismiss) private var dismiss
    @StateObject private var contentManager = MagicContentManager()
    
    var body: some View {
        NavigationView {
            VStack {
                // 顶部导航栏
                HStack {
                    Button("返回") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("Magic World")
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button("重新生成") {
                        contentManager.regenerateContent(from: dreamEntry)
                    }
                    .foregroundColor(.white)
                    .opacity(contentManager.isLoading ? 0.5 : 1.0)
                    .disabled(contentManager.isLoading)
                }
                .padding()
                
                // 内容区域
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        if contentManager.isLoading {
                            LoadingView()
                        } else {
                            ForEach(Array(contentManager.displayedBlocks.enumerated()), id: \.element.id) { index, block in
                                GeneratedContentBlockView(block: block, index: index) {
                                    // 点击或时间间隔后显示下一个块
                                    contentManager.showNextBlock()
                                }
                            }
                            
                            // 显示"点击继续"或"已完成"提示
                            if contentManager.hasMoreBlocks {
                                Button("点击继续") {
                                    contentManager.showNextBlock()
                                }
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.blue.opacity(0.6))
                                .cornerRadius(10)
                            } else if !contentManager.generatedBlocks.isEmpty {
                                Text("✨ 生成完成 ✨")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding()
                            }
                        }
                    }
                    .padding()
                }
            }
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.purple.opacity(0.8), Color.blue.opacity(0.8)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        .onAppear {
            contentManager.generateContent(from: dreamEntry)
        }
    }
}

// 魔法内容管理器
class MagicContentManager: ObservableObject {
    @Published var generatedBlocks: [GeneratedContentBlock] = []
    @Published var displayedBlocks: [GeneratedContentBlock] = []
    @Published var isLoading = false
    
    var hasMoreBlocks: Bool {
        displayedBlocks.count < generatedBlocks.count
    }
    
    func generateContent(from dreamEntry: DreamEntry) {
        isLoading = true
        
        // 模拟向后端发送梦境数据并接收生成的内容
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            // 模拟后端返回的内容块
            self.generatedBlocks = [
                .text(id: UUID(), content: "基于您的梦境，我为您生成了一个奇幻的故事..."),
                .text(id: UUID(), content: "在梦境的深处，隐藏着一个神秘的世界..."),
                .image(id: UUID(), imageUrl: "https://example.com/dream-image.jpg"),
                .text(id: UUID(), content: "这个世界充满了奇迹和魔法..."),
                .audio(id: UUID(), audioUrl: "https://example.com/dream-audio.mp3")
            ]
            
            self.isLoading = false
            
            // 开始显示第一个块
            self.showNextBlock()
        }
    }
    
    func regenerateContent(from dreamEntry: DreamEntry) {
        displayedBlocks.removeAll()
        generateContent(from: dreamEntry)
    }
    
    func showNextBlock() {
        guard hasMoreBlocks else { return }
        
        let nextIndex = displayedBlocks.count
        let nextBlock = generatedBlocks[nextIndex]
        
        withAnimation(.easeInOut(duration: 0.5)) {
            displayedBlocks.append(nextBlock)
        }
        
        // 自动显示下一个块（可选）
        if hasMoreBlocks {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                // 这里可以根据需要自动显示下一个块
                // self.showNextBlock()
            }
        }
    }
}

// 生成内容块视图
struct GeneratedContentBlockView: View {
    let block: GeneratedContentBlock
    let index: Int
    let onTap: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            switch block {
            case .text(_, let content):
                Text(content)
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(10)
                    .onTapGesture {
                        onTap()
                    }
                
            case .image(_, let imageUrl):
                AsyncImage(url: URL(string: imageUrl)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                } placeholder: {
                    Rectangle()
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 200)
                        .overlay(
                            Text("🖼️ 图片生成中...")
                                .foregroundColor(.white)
                        )
                }
                .frame(maxHeight: 300)
                .cornerRadius(10)
                .onTapGesture {
                    onTap()
                }
                
            case .audio(_, _):
                HStack {
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                    
                    Text("🎵 音频内容")
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(10)
                .onTapGesture {
                    onTap()
                }
                
            case .video(_, _):
                HStack {
                    Image(systemName: "play.rectangle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                    
                    Text("🎬 视频内容")
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(10)
                .onTapGesture {
                    onTap()
                }
            }
        }
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }
}

// 加载视图
struct LoadingView: View {
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 20) {
            Circle()
                .stroke(Color.white.opacity(0.3), lineWidth: 4)
                .frame(width: 50, height: 50)
                .overlay(
                    Circle()
                        .trim(from: 0, to: 0.7)
                        .stroke(Color.white, lineWidth: 4)
                        .rotationEffect(.degrees(isAnimating ? 360 : 0))
                        .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: isAnimating)
                )
            
            Text("正在生成魔法内容...")
                .font(.headline)
                .foregroundColor(.white)
        }
        .onAppear {
            isAnimating = true
        }
    }
}

// 梦境分析主视图
struct DreamAnalysisView: View {
    let dreamEntry: DreamEntry
    @Environment(\.dismiss) private var dismiss
    @StateObject private var analysisManager = DreamAnalysisManager()
    @State private var currentPhase: AnalysisPhase = .keywords
    @State private var showKeywords = false
    
    enum AnalysisPhase {
        case keywords
        case questions
        case result
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // 顶部导航栏
                HStack {
                    Button("返回") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("梦境分析")
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    // 占位符保持对称
                    Text("")
                        .frame(width: 40)
                }
                .padding()
                
                // 内容区域
                Group {
                    switch currentPhase {
                    case .keywords:
                        KeywordsView(
                            keywords: analysisManager.keywords,
                            showKeywords: $showKeywords,
                            isLoading: analysisManager.isLoading
                        ) {
                            // 点击屏幕后进入问答环节
                            currentPhase = .questions
                        }
                    case .questions:
                        QuestionsView(
                            questions: analysisManager.questions,
                            currentIndex: analysisManager.currentQuestionIndex,
                            isLoading: analysisManager.isLoading
                        ) { answer in
                            analysisManager.answerQuestion(answer)
                            
                            // 检查是否所有问题都回答完了
                            if analysisManager.currentQuestionIndex >= analysisManager.questions.count {
                                currentPhase = .result
                            }
                        }
                    case .result:
                        ResultView(
                            result: analysisManager.analysisResult,
                            isLoading: analysisManager.isLoading
                        )
                    }
                }
            }
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.purple.opacity(0.8), Color.blue.opacity(0.8)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        .onAppear {
            analysisManager.startAnalysis(dreamEntry: dreamEntry)
            // 延迟显示关键词动画
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                showKeywords = true
            }
        }
    }
}

// 关键词展示视图
struct KeywordsView: View {
    let keywords: [DreamKeyword]
    @Binding var showKeywords: Bool
    let isLoading: Bool
    let onTap: () -> Void
    
    var body: some View {
        VStack {
            Spacer()
            
            if isLoading {
                VStack(spacing: 20) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                    
                    Text("正在分析您的梦境...")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                }
            } else {
                VStack(spacing: 60) {
                    Text("从您的梦境中提取的关键词")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white)
                        .opacity(showKeywords ? 1 : 0)
                        .animation(.easeInOut(duration: 0.8), value: showKeywords)
                    
                    // 星宿布局
                    ConstellationView(keywords: keywords, showKeywords: $showKeywords)
                    
                    if showKeywords {
                        Text("轻触屏幕继续")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.top, 20)
                            .opacity(showKeywords ? 1 : 0)
                            .animation(.easeInOut(duration: 0.8).delay(2.0), value: showKeywords)
                    }
                }
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .onTapGesture {
            if showKeywords && !isLoading {
                onTap()
            }
        }
    }
}

// 星宿布局视图
struct ConstellationView: View {
    let keywords: [DreamKeyword]
    @Binding var showKeywords: Bool
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            ZStack {
                // 连接线条
                if showKeywords && keywords.count >= 3 {
                    ConstellationLines(width: width, height: height)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        .opacity(showKeywords ? 1 : 0)
                        .animation(.easeInOut(duration: 1.0).delay(1.2), value: showKeywords)
                }
                
                // 装饰性几何图案
                if showKeywords {
                    DecorationShapes(width: width, height: height)
                        .opacity(showKeywords ? 0.4 : 0)
                        .animation(.easeInOut(duration: 1.0).delay(1.5), value: showKeywords)
                }
                
                // 关键词位置
                if keywords.count >= 3 {
                    // 第一个词 - 左上
                    KeywordStar(keyword: keywords[0], index: 0, showKeywords: $showKeywords)
                        .position(x: width * 0.25, y: height * 0.3)
                    
                    // 第二个词 - 右上
                    KeywordStar(keyword: keywords[1], index: 1, showKeywords: $showKeywords)
                        .position(x: width * 0.75, y: height * 0.2)
                    
                    // 第三个词 - 中下
                    KeywordStar(keyword: keywords[2], index: 2, showKeywords: $showKeywords)
                        .position(x: width * 0.5, y: height * 0.7)
                }
            }
        }
        .frame(height: 300)
    }
}

// 单个关键词星星
struct KeywordStar: View {
    let keyword: DreamKeyword
    let index: Int
    @Binding var showKeywords: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            // 星星图案
            StarShape()
                .fill(keyword.color)
                .frame(width: 12, height: 12)
                .scaleEffect(showKeywords ? 1 : 0)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(Double(index) * 0.3 + 0.8), value: showKeywords)
            
            // 关键词文字
            Text(keyword.text)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
                .scaleEffect(showKeywords ? 1 : 0.3)
                .opacity(showKeywords ? 1 : 0)
                .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(Double(index) * 0.3), value: showKeywords)
        }
    }
}

// 星星形状
struct StarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let innerRadius = outerRadius * 0.4
        
        for i in 0..<10 {
            let angle = Double(i) * .pi / 5 - .pi / 2
            let radius = i.isMultiple(of: 2) ? outerRadius : innerRadius
            let x = center.x + cos(angle) * radius
            let y = center.y + sin(angle) * radius
            
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
}

// 连接线条
struct ConstellationLines: Shape {
    let width: CGFloat
    let height: CGFloat
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        // 计算三个点的位置
        let point1 = CGPoint(x: width * 0.25, y: height * 0.3)
        let point2 = CGPoint(x: width * 0.75, y: height * 0.2)
        let point3 = CGPoint(x: width * 0.5, y: height * 0.7)
        
        // 连接三个点形成三角形
        path.move(to: point1)
        path.addLine(to: point2)
        path.addLine(to: point3)
        path.addLine(to: point1)
        
        return path
    }
}

// 装饰性几何图案
struct DecorationShapes: View {
    let width: CGFloat
    let height: CGFloat
    
    var body: some View {
        ZStack {
            // 小圆点装饰
            Circle()
                .fill(Color.white.opacity(0.3))
                .frame(width: 3, height: 3)
                .position(x: width * 0.15, y: height * 0.15)
            
            Circle()
                .fill(Color.white.opacity(0.2))
                .frame(width: 2, height: 2)
                .position(x: width * 0.85, y: height * 0.35)
            
            Circle()
                .fill(Color.white.opacity(0.25))
                .frame(width: 4, height: 4)
                .position(x: width * 0.3, y: height * 0.8)
            
            Circle()
                .fill(Color.white.opacity(0.2))
                .frame(width: 2, height: 2)
                .position(x: width * 0.8, y: height * 0.75)
            
            // 小星星装饰
            SmallStarShape()
                .fill(Color.white.opacity(0.3))
                .frame(width: 8, height: 8)
                .position(x: width * 0.1, y: height * 0.5)
            
            SmallStarShape()
                .fill(Color.white.opacity(0.2))
                .frame(width: 6, height: 6)
                .position(x: width * 0.9, y: height * 0.6)
        }
    }
}

// 小星星形状
struct SmallStarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let innerRadius = outerRadius * 0.5
        
        for i in 0..<8 {
            let angle = Double(i) * .pi / 4 - .pi / 2
            let radius = i.isMultiple(of: 2) ? outerRadius : innerRadius
            let x = center.x + cos(angle) * radius
            let y = center.y + sin(angle) * radius
            
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
}

// 问答视图
struct QuestionsView: View {
    let questions: [DreamQuestion]
    let currentIndex: Int
    let isLoading: Bool
    let onAnswer: (String) -> Void
    
    var body: some View {
        VStack {
            Spacer()
            
            if isLoading {
                VStack(spacing: 20) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                    
                    Text("正在生成分析结果...")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                }
            } else if currentIndex < questions.count {
                let currentQuestion = questions[currentIndex]
                
                VStack(spacing: 30) {
                    // 进度指示器
                    HStack {
                        ForEach(0..<questions.count, id: \.self) { index in
                            Circle()
                                .fill(index <= currentIndex ? Color.white : Color.white.opacity(0.3))
                                .frame(width: 10, height: 10)
                        }
                    }
                    .padding(.bottom, 20)
                    
                    // 问题
                    Text(currentQuestion.question)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                    
                    // 选项
                    VStack(spacing: 15) {
                        ForEach(currentQuestion.options, id: \.self) { option in
                            Button(action: {
                                onAnswer(option)
                            }) {
                                Text(option)
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 15)
                                    .background(
                                        RoundedRectangle(cornerRadius: 15)
                                            .stroke(Color.white.opacity(0.5), lineWidth: 1)
                                            .background(
                                                RoundedRectangle(cornerRadius: 15)
                                                    .fill(Color.white.opacity(0.1))
                                            )
                                    )
                            }
                            .padding(.horizontal, 30)
                        }
                    }
                }
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// 结果展示视图
struct ResultView: View {
    let result: DreamAnalysisResult?
    let isLoading: Bool
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 25) {
                if isLoading {
                    VStack(spacing: 20) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.5)
                        
                        Text("正在生成分析结果...")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let result = result {
                    VStack(alignment: .leading, spacing: 25) {
                        // 标题
                        Text(result.title)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.leading)
                        
                        // 描述
                        Text(result.description)
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.9))
                            .lineSpacing(4)
                        
                        // 洞察
                        VStack(alignment: .leading, spacing: 15) {
                            Text("🔮 深层洞察")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                            
                            ForEach(result.insights, id: \.self) { insight in
                                HStack(alignment: .top, spacing: 10) {
                                    Text("•")
                                        .foregroundColor(.white.opacity(0.7))
                                    Text(insight)
                                        .font(.system(size: 16))
                                        .foregroundColor(.white.opacity(0.9))
                                        .lineSpacing(3)
                                }
                            }
                        }
                        .padding(.top, 10)
                        
                        // 建议
                        VStack(alignment: .leading, spacing: 15) {
                            Text("💡 行动建议")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                            
                            ForEach(result.recommendations, id: \.self) { recommendation in
                                HStack(alignment: .top, spacing: 10) {
                                    Text("•")
                                        .foregroundColor(.white.opacity(0.7))
                                    Text(recommendation)
                                        .font(.system(size: 16))
                                        .foregroundColor(.white.opacity(0.9))
                                        .lineSpacing(3)
                                }
                            }
                        }
                        .padding(.top, 10)
                        
                        // 底部装饰
                        HStack {
                            Spacer()
                            Text("✨ 愿您的梦境指引人生之路 ✨")
                                .font(.system(size: 14))
                                .italic()
                                .foregroundColor(.white.opacity(0.6))
                            Spacer()
                        }
                        .padding(.top, 30)
                    }
                }
            }
            .padding(30)
        }
    }
}

// 新增：按钮信息结构
struct ButtonInfo {
    let title: String
    let backgroundColor: Color?
    let backgroundGradient: LinearGradient?
    let backgroundImage: String?
    let textColor: Color
    let width: CGFloat?
    let action: () -> Void
    
    // 便利初始化器 - 纯色背景
    init(title: String, backgroundColor: Color, textColor: Color, width: CGFloat?, action: @escaping () -> Void) {
        self.title = title
        self.backgroundColor = backgroundColor
        self.backgroundGradient = nil
        self.backgroundImage = nil
        self.textColor = textColor
        self.width = width
        self.action = action
    }
    
    // 便利初始化器 - 渐变背景
    init(title: String, backgroundGradient: LinearGradient, textColor: Color, width: CGFloat?, action: @escaping () -> Void) {
        self.title = title
        self.backgroundColor = nil
        self.backgroundGradient = backgroundGradient
        self.backgroundImage = nil
        self.textColor = textColor
        self.width = width
        self.action = action
    }
    
    // 便利初始化器 - 图片背景
    init(title: String, backgroundImage: String, textColor: Color, width: CGFloat?, action: @escaping () -> Void) {
        self.title = title
        self.backgroundColor = nil
        self.backgroundGradient = nil
        self.backgroundImage = backgroundImage
        self.textColor = textColor
        self.width = width
        self.action = action
    }
}

// 新增：Tell Fortune 主视图
struct TellFortuneView: View {
    let dreams: [DreamEntry]
    @ObservedObject var fortuneManager: FortuneManager // 修改：使用传入的 FortuneManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var currentPage = 1
    @State private var dragOffset: CGSize = .zero
    @State private var selected = false
    var myTapView: some View {
        Group {
            switch currentPage {
            case 1:
                Bucket_note(isSignSelected: $selected)
//                EmptyView()
            case 2:
                FortuneSignPageView(fortuneManager: fortuneManager, dreams: dreams).offset(y:200)
            case 3:
                FortuneKeywordsPageView(fortuneManager: fortuneManager)
            case 4:
                FortuneAnalysisPageView(fortuneManager: fortuneManager, dreams: dreams)
            case 5:
                FortuneNoteBox()
            default:
                EmptyView()
            }
        }
    }
    var body: some View {
        ZStack {
            // 星空背景
            StarryBackgroundView()
            
            VStack(spacing: 0) {
                // 顶部导航
                HStack {
                    Button("TODAY") {
                        // 可以添加今日运势的功能
                    }
                    .foregroundColor(.white)
                    
                    
                    Spacer()
                    
                    Button("LIBRARY") {
                        // 可以添加历史记录的功能
                    }
                    .foregroundColor(.white)
                   
                }
                .padding(.horizontal, 40)
                .padding(.top, 60)
                Spacer()
                ZStack{
                    myTapView

                        
                }
                .frame(width:200, height: 300)
                       .gesture(
                    DragGesture()
                        .onChanged { value in
                            dragOffset = value.translation
                        }
                        .onEnded { value in
                            let threshold: CGFloat = 50
                            if value.translation.width > threshold && currentPage > 0 {
                                // 右滑，回到上一页
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    currentPage -= 1
                                    print(currentPage)
                                }
                            } else if value.translation.width < -threshold && currentPage < 5 {
                                // 左滑，进入下一页
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    currentPage += 1
                                    print(currentPage)
                                }
                            }
                            dragOffset = .zero
                        }
                )
                // ZStack{
                //     myTapView
                // }.background(Color.white)
                //     .frame(height: 200)
                //   .gesture(
                //     DragGesture()
                //         .onChanged { value in
                //             dragOffset = value.translation
                //         }
                //         .onEnded { value in
                //             let threshold: CGFloat = 50
                //             if value.translation.width > threshold && currentPage > 0 {
                //                 // 右滑，回到上一页
                //                 withAnimation(.easeInOut(duration: 0.3)) {
                //                     currentPage -= 1
                //                 }
                //             } else if value.translation.width < -threshold && currentPage < 2 {
                //                 // 左滑，进入下一页
                //                 withAnimation(.easeInOut(duration: 0.3)) {
                //                     currentPage += 1
                //                 }
                //             }
                //             dragOffset = .zero
                //         }
                // )
                // // 主要内容区域
                // TabView(selection: $currentPage) {
                //      Bucket_note(isSignSelected: $selected)
                //         .tag(1)
                //     // 第一页：签出现动画
                //     FortuneSignPageView(fortuneManager: fortuneManager, dreams: dreams)
                //         .tag(2)
                    
                //     // 第二页：关键词页面
                //     FortuneKeywordsPageView(fortuneManager: fortuneManager)
                //         .tag(3)
                    
                //     // 第三页：分析页面
                //     FortuneAnalysisPageView(fortuneManager: fortuneManager, dreams: dreams)
                //         .tag(4)
                //     FortuneNoteBox()
                //         .tag(5)

                // }
                // .clipped(antialiased: false)
                // .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                // .gesture(
                //     DragGesture()
                //         .onChanged { value in
                //             dragOffset = value.translation
                //         }
                //         .onEnded { value in
                //             let threshold: CGFloat = 50
                //             if value.translation.width > threshold && currentPage > 0 {
                //                 // 右滑，回到上一页
                //                 withAnimation(.easeInOut(duration: 0.3)) {
                //                     currentPage -= 1
                //                 }
                //             } else if value.translation.width < -threshold && currentPage < 2 {
                //                 // 左滑，进入下一页
                //                 withAnimation(.easeInOut(duration: 0.3)) {
                //                     currentPage += 1
                //                 }
                //             }
                //             dragOffset = .zero
                //         }
                // )
                
                Spacer()
                
                // 按键渲染区域
                let buttons = getButtonsForCurrentPage()
                if buttons.count > 1 {
                    // 多个按钮水平排列
                    HStack(spacing: 10) {
                        ForEach(buttons, id: \.title) { buttonInfo in
                            Button(buttonInfo.title) {
                                buttonInfo.action()
                            }
                            .foregroundColor(buttonInfo.textColor)
                            .font(.system(size: 16, weight: .medium))
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .frame(width: buttonInfo.width, height: 45)
                            .background(
                                Group {
                                    if let imageName = buttonInfo.backgroundImage {
                                        Image(imageName)
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(width: buttonInfo.width, height: 45)
                                            .clipped()
                                    } else if let gradient = buttonInfo.backgroundGradient {
                                        gradient
                                    } else if let color = buttonInfo.backgroundColor {
                                        color
                                    } else {
                                        Color.clear
                                    }
                                }
                            )
                            .cornerRadius(8)
                        }
                    }
                    .padding(.bottom, 20)
                } else {
                    // 单个按钮垂直布局
                    VStack(spacing: 15) {
                        ForEach(buttons, id: \.title) { buttonInfo in
                            Button(buttonInfo.title) {
                                buttonInfo.action()
                            }
                            .foregroundColor(buttonInfo.textColor)
                            .font(.system(size: 16, weight: .medium))
                            .padding(.horizontal, 25)
                            .padding(.vertical, 12)
                            .frame(width: buttonInfo.width, height: 50)
                            .background(
                                Group {
                                    if let imageName = buttonInfo.backgroundImage {
                                        Image(imageName)
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(width: buttonInfo.width, height: 50)
                                            .clipped()
                                    } else if let gradient = buttonInfo.backgroundGradient {
                                        gradient
                                    } else if let color = buttonInfo.backgroundColor {
                                        color
                                    } else {
                                        Color.clear
                                    }
                                }
                            )
                            .cornerRadius(8)
                        }
                    }
                    .padding(.bottom, 20)
                }
                
                // 底部返回按钮
                Button("BACK TO HOME") {
                    dismiss()
                }
                .frame(maxWidth: .infinity, maxHeight: 50)
                .background(Color.gray)
                .foregroundColor(.white)
//                .padding(.bottom, 40)
            }
        }
        .onAppear {
            if fortuneManager.currentResult == nil {
                fortuneManager.startNewFortune(dreams: dreams)
            }
        }
    }
    
    // 创建梦幻粉色渐变
    private func createDreamyPinkGradient() -> LinearGradient {
        let gradients = [
            // 梦幻粉紫渐变
            LinearGradient(
                colors: [
                    Color(red: 1.0, green: 0.7, blue: 0.9),  // 浅粉色
                    Color(red: 0.9, green: 0.5, blue: 0.8),  // 中粉色
                    Color(red: 0.8, green: 0.4, blue: 0.9)   // 紫粉色
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            // 粉色到紫色渐变
            LinearGradient(
                colors: [
                    Color(red: 1.0, green: 0.6, blue: 0.8),  // 粉色
                    Color(red: 0.9, green: 0.4, blue: 0.9),  // 粉紫色
                    Color(red: 0.7, green: 0.3, blue: 1.0)   // 紫色
                ],
                startPoint: .top,
                endPoint: .bottom
            ),
            // 温暖粉色渐变
            LinearGradient(
                colors: [
                    Color(red: 1.0, green: 0.8, blue: 0.9),  // 很浅的粉色
                    Color(red: 1.0, green: 0.6, blue: 0.8),  // 粉色
                    Color(red: 0.9, green: 0.5, blue: 0.7)   // 深粉色
                ],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
        ]
        return gradients.randomElement() ?? gradients[0]
    }
    
    // 根据当前页面获取对应的按钮
    private func getButtonsForCurrentPage() -> [ButtonInfo] {
        let screenWidth = UIScreen.main.bounds.width
        let buttonWidth = screenWidth * 0.9
        
        switch currentPage {
        case 1:
            // Page 1: 根据 selected 状态显示不同按钮
            if selected {
                return [
                    ButtonInfo(
                        title: "确定",
                        backgroundImage: "pink",
                        textColor: .white,
                        width: buttonWidth,
                        action: {
                            // 确定按钮的操作
                            print("确定 button tapped")
                            // 确定后进入下一页
                            withAnimation(.easeInOut(duration: 0.5)) {
                                currentPage = 2
                            }
                        }
                    )
                ]
            } else {
                return [
                    ButtonInfo(
                        title: "抽取签",
                        backgroundColor: Color(red: 0.8, green: 0.8, blue: 0.6, opacity: 0.8), // 黄灰色
                        textColor: .black,
                        width: buttonWidth,
                        action: {
                            // 抽取签按钮的操作
                            print("抽取签 button tapped")
                            // 这里可以添加抽取签的逻辑，比如自动选择一个签
                            // 或者提示用户从签筒中选择
                        }
                    )
                ]
            }
        case 2:
            // FortuneSignPageView: 转运和预知运势按钮
            return [
                ButtonInfo(
                    title: "转运",
                    backgroundColor: Color.gray,
                    textColor: .white,
                    width: buttonWidth * 0.45, // 两个按钮各占约45%宽度
                    action: {
                        print("转运 button tapped")
                        // 这里可以添加转运逻辑
                    }
                ),
                ButtonInfo(
                    title: "预知运势",
//                    backgroundColor: Color.blue.opacity(0.8),
                    backgroundImage: "pink",
                    textColor: .black,
                    width: buttonWidth * 0.45,
                    action: {
                        print("预知运势 button tapped")
                        // 这里可以添加预知运势逻辑
                    }
                )
            ]
        case 3:
            return [
                ButtonInfo(
                    title: "Sample",
                    backgroundColor: Color.white.opacity(0.9),
                    textColor: .black,
                    width: nil,
                    action: {
                        print("Sample button tapped on page \(currentPage)")
                    }
                )
            ]
        case 4:
            return [
                ButtonInfo(
                    title: "Sample",
                    backgroundColor: Color.white.opacity(0.9),
                    textColor: .black,
                    width: nil,
                    action: {
                        print("Sample button tapped on page \(currentPage)")
                    }
                )
            ]
        case 5:
            return [
                ButtonInfo(
                    title: "Sample",
                    backgroundColor: Color.white.opacity(0.9),
                    textColor: .black,
                    width: nil,
                    action: {
                        print("Sample button tapped on page \(currentPage)")
                    }
                )
            ]
        default:
            return []
        }
    }
}

// 新增：星空背景视图
struct StarryBackgroundView: View {
    @State private var animateStars = false
    
    var body: some View {
        ZStack {
            // 深色背景
            Color.black
                .ignoresSafeArea()
            
            // 星星
            ForEach(0..<100, id: \.self) { index in
                Circle()
                    .fill(Color.white)
                    .frame(width: CGFloat.random(in: 1...3), height: CGFloat.random(in: 1...3))
                    .position(
                        x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
                        y: CGFloat.random(in: 0...UIScreen.main.bounds.height)
                    )
                    .opacity(animateStars ? 0.3 : 1.0)
                    .animation(
                        Animation.easeInOut(duration: Double.random(in: 1...3))
                            .repeatForever(autoreverses: true)
                            .delay(Double.random(in: 0...2)),
                        value: animateStars
                    )
            }
        }
        .onAppear {
            animateStars = true
        }
    }
}
struct IntersectImageView: View {
    let textContent: String
    let imageWidth: CGFloat = 300
    let imageHeight: CGFloat = 800
    let rotationAngle: Double
    var body: some View {
        // 外层VStack用于居中，并确保背景覆盖
        ZStack {
            Image("Intersect 1") // 确保你的Assets.xcassets中有名为"Intersect"的图片
                .resizable()
                .aspectRatio(contentMode: .fit)
                // .background(
                //     LinearGradient(
                //         stops: [
                //             Gradient.Stop(color: Color(red: 0.19, green: 0.19, blue: 0.19), location: 0.00),
                //             Gradient.Stop(color: Color(red: 0.85, green: 0.85, blue: 0.85), location: 1.00),
                //         ],
                //         startPoint: UnitPoint(x: 0.5, y: 0.04),
                //         endPoint: UnitPoint(x: 0.5, y: 1)
                //     )
                // )
                .shadow(color: .white.opacity(0.2), radius: 22, x: 0, y: 0)
                .blur(radius: 2)
                
            Text(textContent) // 显示传入的文字内容
                .font(.system(size: 30)) // 可以根据需要调整字体大小
                .fontWeight(.bold)
                .foregroundColor(.white) // 文字颜色
                // 你可以添加更多文字修饰符，比如 .shadow(), .offset() 等来调整文字位置和样式
                .offset(y: -imageHeight / 4)
        }
        .frame(maxWidth: imageWidth, maxHeight: imageHeight) // 填充整个可用空间
        .rotationEffect(Angle(degrees: rotationAngle))
        // 确保你的StarryBackgroundView也在这个VStack外面或者在ZStack里正确堆叠
    }
}




struct FortuneNoteBox: View {
    var body: some View {
        ZStack { // 使用 ZStack 允许元素重叠
            // 第一个图片视图（左侧）
            IntersectImageView(
                textContent: "占卜",
                rotationAngle: -10
            )
            .scaleEffect(0.7) // 整体缩小到 70%
            .offset(x: -80) // 向左移动，创建重叠
            .zIndex(1) // 确保在中间视图下方

            // 第二个图片视图（中间）
            IntersectImageView(
                textContent: "姻缘",
                rotationAngle: 0
            )
            .scaleEffect(0.9) // 整体缩小到 90% (比两侧大)
            .zIndex(2) // 确保在两侧视图上方

            // 第三个图片视图（右侧）
            IntersectImageView(
                textContent: "事业",
                rotationAngle: 10
            )
            .scaleEffect(0.7) // 整体缩小到 70%
            .offset(x: 80) // 向右移动，创建重叠
            .zIndex(1) // 确保在中间视图下方
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity) // 确保整个容器视图尽可能填充空间
    }
}



// 签筒组件






// 新增：第一页 - 签出现动画
struct FortuneSignPageView: View {
    @ObservedObject var fortuneManager: FortuneManager
    let dreams: [DreamEntry]
    
    @State private var showSign = false
    @State private var animateText = false
    @State private var textIndex = 0
    @State private var isFlipped = false // 新增：翻转状态
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            if let result = fortuneManager.currentResult {
                // 签的容器 - 支持翻转
                ZStack {
                    // 签的背景
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.yellow.opacity(0.9))
                        .frame(width: 280, height: 800)
                        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                        .scaleEffect(showSign ? 1.0 : 0.1)
                        .animation(.spring(response: 0.8, dampingFraction: 0.6), value: showSign)
                    
                    // 签的内容 - 根据翻转状态显示不同内容
                    VStack(spacing: 20) {
                        if !isFlipped {
                            // 正面：显示签的内容
                            VStack(spacing: 20) {
                                // 签的标题
                                Text(result.sign.title)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.black)
                                    .opacity(animateText ? 1.0 : 0.0)
                                    .animation(.easeIn(duration: 0.5).delay(1.0), value: animateText)
                                
                                // 签的内容
                                Text(result.sign.content)
                                    .font(.body)
                                    .foregroundColor(.black)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 20)
                                    .opacity(animateText ? 1.0 : 0.0)
                                    .animation(.easeIn(duration: 0.5).delay(1.5), value: animateText)
                                
                                // 签的等级
                                Text(result.sign.level.rawValue)
                                    .font(.caption)
                                    .foregroundColor(.red)
                                    .opacity(animateText ? 1.0 : 0.0)
                                    .animation(.easeIn(duration: 0.5).delay(2.0), value: animateText)
                                
                                // 提示文字
                                Text("点击查看含义")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                                    .opacity(animateText ? 0.7 : 0.0)
                                    .animation(.easeIn(duration: 0.5).delay(2.5), value: animateText)
                            }
                        } else {
                            // 背面：显示签的含义
                            VStack(spacing: 20) {
                                Text("签文解释")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.black)
                                
                                ScrollView {
                                    Text(result.sign.meaning)
                                        .font(.body)
                                        .foregroundColor(.black)
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal, 20)
                                        .lineSpacing(4)
                                }
                                .frame(maxHeight: 250)
                                
                                Text("点击返回")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                                    .opacity(0.7)
                            }
                        }
                    }
                    .padding(30)
                }
                .rotation3DEffect(
                    .degrees(isFlipped ? 180 : 0),
                    axis: (x: 0, y: 1, z: 0)
                )
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.6)) {
                        isFlipped.toggle()
                    }
                }
            } else {
                // 加载中
                ProgressView("正在抽签...")
                    .foregroundColor(.white)
            }
            
            Spacer()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showSign = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    animateText = true
                }
            }
        }
    }
}

// 新增：第二页 - 关键词页面
struct FortuneKeywordsPageView: View {
    @ObservedObject var fortuneManager: FortuneManager
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Text("梦境关键词")
                .font(.title)
                .foregroundColor(.white)
                .fontWeight(.medium)
            
            if fortuneManager.isGeneratingKeywords {
                ProgressView("加载中...")
                    .foregroundColor(.white)
            } else if let result = fortuneManager.currentResult, !result.dreamKeywords.isEmpty {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 20) {
                    ForEach(result.dreamKeywords, id: \.self) { keyword in
                        Text(keyword)
                            .font(.headline)
                            .foregroundColor(.black)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color.white.opacity(0.9))
                            .cornerRadius(20)
                    }
                }
                .padding(.horizontal, 40)
            } else {
                Text("暂无关键词")
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
        }
    }
}

// 新增：第三页 - 分析页面
struct FortuneAnalysisPageView: View {
    @ObservedObject var fortuneManager: FortuneManager
    let dreams: [DreamEntry]
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Text("运势分析")
                .font(.title)
                .foregroundColor(.white)
                .fontWeight(.medium)
            
            if fortuneManager.isGeneratingAnalysis {
                ProgressView("加载中...")
                    .foregroundColor(.white)
            } else if let result = fortuneManager.currentResult, !result.fortuneAnalysis.isEmpty {
                ScrollView {
                    Text(result.fortuneAnalysis)
                        .font(.body)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                        .lineSpacing(4)
                        .padding(.horizontal, 30)
                }
                .frame(maxHeight: 300)
                
                if fortuneManager.canDrawToday {
                    Button("转运 (剩余 \(fortuneManager.remainingDraws) 次)") {
                        fortuneManager.startNewFortune(dreams: dreams)
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.9))
                    .cornerRadius(25)
                }
            } else {
                Text("正在分析中...")
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
        }
    }
}
