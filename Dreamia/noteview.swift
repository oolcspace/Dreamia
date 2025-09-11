//import SwiftUI
//
//struct CustomPath: View {
//    let id: Int
//    @Binding var selectedId: Int?
//    
//    var isSelected: Bool {
//        selectedId == id
//    }
//    
//    var body: some View {
//        GeometryReader { geometry in
//            let centerX = geometry.size.width / 2
//            let centerY = geometry.size.height / 2
//            ZStack {
//                
//                // 荧光边缘效果 - 只在选中时显示
//                if isSelected {
//                    ZStack {
//                        // 矩形荧光边缘
//                        Path { path in
//                            path.addRect(CGRect(x: 360, y: 85, width: 75, height: 400))
//                        }
//                        .stroke(Color.cyan, lineWidth: 8)
//                        .blur(radius: 6)
//                        .opacity(0.8)
//                        
//                        Path { path in
//                            path.addRect(CGRect(x: 360, y: 85, width: 75, height: 400))
//                        }
//                        .stroke(Color.white, lineWidth: 2)
//                        .blur(radius: 2)
//                        
//                        // 椭圆荧光边缘
//                        Path { path in
//                            path.addEllipse(in: CGRect(x: 340, y: 55, width: 60, height: 60))
//                        }
//                        .stroke(Color.cyan, lineWidth: 6)
//                        .blur(radius: 4)
//                        .opacity(0.8)
//                        
//                        Path { path in
//                            path.addEllipse(in: CGRect(x: 340, y: 55, width: 60, height: 60))
//                        }
//                        .stroke(Color.white, lineWidth: 1)
//                        .blur(radius: 1)
//                        
//                        Path { path in
//                            path.addEllipse(in: CGRect(x: 395, y: 55, width: 60, height: 60))
//                        }
//                        .stroke(Color.cyan, lineWidth: 6)
//                        .blur(radius: 4)
//                        .opacity(0.8)
//                        
//                        Path { path in
//                            path.addEllipse(in: CGRect(x: 395, y: 55, width: 60, height: 60))
//                        }
//                        .stroke(Color.white, lineWidth: 1)
//                        .blur(radius: 1)
//                        
//                        Path { path in
//                            path.addEllipse(in: CGRect(x: 368, y: 34, width: 60, height: 60))
//                        }
//                        .stroke(Color.cyan, lineWidth: 6)
//                        .blur(radius: 4)
//                        .opacity(0.8)
//                        
//                        Path { path in
//                            path.addEllipse(in: CGRect(x: 368, y: 34, width: 60, height: 60))
//                        }
//                        .stroke(Color.white, lineWidth: 1)
//                        .blur(radius: 1)
//                    }
//                    .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: isSelected)
//                }
//                
//                // 原始图形
//                ZStack {
//                    // Shape 1: 矩形 (Z-Index: 1)
//                    Path { path in
//                        path.addRect(CGRect(x: 360, y: 85, width: 75, height: 400))
//                    }
//                    .fill(Color.blue.opacity(1))
//                    
//                    // Shape 2: 椭圆 (Z-Index: 1)
//                    Path { path in
//                        path.addEllipse(in: CGRect(x: 340, y: 55, width: 60, height: 60))
//                    }
//                    .fill(Color.blue.opacity(1))
//                    
//                    // Shape 3: 椭圆 (Z-Index: 3)
//                    Path { path in
//                        path.addEllipse(in: CGRect(x: 395, y: 55, width: 60, height: 60))
//                    }
//                    .fill(Color.blue.opacity(1))
//                    
//                    // Shape 4: 椭圆 (Z-Index: 4)
//                    Path { path in
//                        path.addEllipse(in: CGRect(x: 368, y: 34, width: 60, height: 60))
//                    }
//                    .fill(Color.blue.opacity(1))
//                    
//                    // Shape 5: 文字 (Z-Index: 6)
//                    Text("life")
//                        .foregroundColor(.black)
//                        .position(x: 395, y: 75)
//                        .scaleEffect(isSelected ? 1.1 : 1.0)
//                }
//                .brightness(isSelected ? 0.05 : 0) // 选中时稍微变亮
//            }
//        }
//        .frame(width: 800, height: 600)
//        // 选中时的轻微移动和缩放
//        .offset(x: isSelected ? 5 : 0, y: isSelected ? -5 : 0)
//        .scaleEffect(isSelected ? 1.02 : 1.0)
//        // 点击手势
//        .onTapGesture {
//            withAnimation(.easeInOut(duration: 0.3)) {
//                selectedId = (selectedId == id) ? nil : id
//            }
//        }
//        // 动画过渡
//        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isSelected)
//    }
//}
//
//struct CustomPath_Previews: PreviewProvider {
//    static var previews: some View {
//        InteractivePathContainer()
//    }
//}
//
//struct InteractivePathContainer: View {
//    @State private var selectedPathId: Int? = nil
//    
//    var body: some View {
//        ZStack {
//            // 背景 - 点击可以取消选择
//            Color.gray.opacity(0.1)
//                .ignoresSafeArea()
//                .onTapGesture {
//                    withAnimation(.easeInOut(duration: 0.3)) {
//                        selectedPathId = nil
//                    }
//                }
//            
//            // 第一个 CustomPath - 底层，左上角
//            CustomPath(id: 1, selectedId: $selectedPathId)
//                .scaleEffect(0.5)
//                .rotationEffect(.degrees(15))
//                .offset(x: 0, y: 0)
//                .zIndex(selectedPathId == 1 ? 10 : 1) // 选中时提升层级
//            
//            // 第二个 CustomPath - 中层，中心
//            CustomPath(id: 2, selectedId: $selectedPathId)
//                .scaleEffect(0.7)
//                .rotationEffect(.degrees(-30))
//                .offset(x: 0, y: 0)
//                .zIndex(selectedPathId == 2 ? 10 : 2)
//            
//            // 第三个 CustomPath - 顶层，右下角
//            CustomPath(id: 3, selectedId: $selectedPathId)
//                .scaleEffect(0.6)
//                .rotationEffect(.degrees(45))
//                .offset(x: 0, y: 0)
//                .zIndex(selectedPathId == 3 ? 10 : 3)
//            
//            // 第四个 CustomPath - 透明叠加
//            CustomPath(id: 4, selectedId: $selectedPathId)
//                .scaleEffect(0.4)
//                .rotationEffect(.degrees(-60))
//                .offset(x: 0, y: 0)
//                .opacity(selectedPathId == 4 ? 1.0 : 0.6) // 选中时完全不透明
//                .zIndex(selectedPathId == 4 ? 10 : 4)
//        }
//        .frame(width: 400, height: 600)
//        .previewLayout(.sizeThatFits)
//    }
//}
import SwiftUI

struct CustomViewAdaptiveDemo: View {
    @State private var containerWidth: CGFloat = 300
    
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                
                Text("自定义View自适应演示")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                // 容器大小控制器
                VStack {
                    Text("容器宽度: \(Int(containerWidth))")
                        .font(.headline)
                    
                    Slider(value: $containerWidth, in: 150...400, step: 10)
                        .padding(.horizontal)
                    
                    Text("👆 拖动滑块改变容器大小")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
                
                // 1. 默认自适应View
                VStack(alignment: .leading) {
                    Text("1. 默认自适应View")
                        .font(.headline)
                    
                    SimpleCard(title: "自适应卡片", subtitle: "这是一个会根据容器大小自动调整的自定义View")
                        .frame(width: containerWidth)
                        .border(Color.red, width: 2)
                    
                    Text("红色边框显示容器大小，卡片会自动适应")
                        .font(.caption)
                        .foregroundColor(.red)
                }
                
                // 2. 固定尺寸View
                VStack(alignment: .leading) {
                    Text("2. 固定尺寸View")
                        .font(.headline)
                    
                    FixedSizeCard()
                        .frame(width: containerWidth)
                        .border(Color.red, width: 2)
                    
                    Text("固定尺寸的View不会适应容器大小")
                        .font(.caption)
                        .foregroundColor(.red)
                }
                
                // 3. 智能响应式View
                VStack(alignment: .leading) {
                    Text("3. 智能响应式View")
                        .font(.headline)
                    
                    ResponsiveCard(title: "响应式卡片", content: "这个卡片会根据可用空间智能调整布局")
                        .frame(width: containerWidth)
                        .border(Color.red, width: 2)
                    
                    Text("根据宽度自动切换紧凑/宽松布局")
                        .font(.caption)
                        .foregroundColor(.red)
                }
                
                // 4. 使用GeometryReader的View
                VStack(alignment: .leading) {
                    Text("4. 使用GeometryReader的View")
                        .font(.headline)
                    
                    GeometryAdaptiveView()
                        .frame(width: containerWidth, height: 120)
                        .border(Color.red, width: 2)
                    
                    Text("使用GeometryReader精确控制布局")
                        .font(.caption)
                        .foregroundColor(.red)
                }
                
                // 5. 动态网格View
                VStack(alignment: .leading) {
                    Text("5. 动态网格View")
                        .font(.headline)
                    
                    DynamicGridView()
                        .frame(width: containerWidth)
                        .border(Color.red, width: 2)
                    
                    Text("根据容器宽度自动调整网格列数")
                        .font(.caption)
                        .foregroundColor(.red)
                }
                
                // 6. 自适应形状View
                VStack(alignment: .leading) {
                    Text("6. 自适应形状View")
                        .font(.headline)
                    
                    AdaptiveShapeView()
                        .frame(width: containerWidth, height: 100)
                        .border(Color.red, width: 2)
                    
                    Text("自定义形状完全适应容器尺寸")
                        .font(.caption)
                        .foregroundColor(.red)
                }
                
                // 7. 条件布局View
                VStack(alignment: .leading) {
                    Text("7. 条件布局View")
                        .font(.headline)
                    
                    ConditionalLayoutView(data: ["项目1", "项目2", "项目3", "项目4"])
                        .frame(width: containerWidth)
                        .border(Color.red, width: 2)
                    
                    Text("根据空间大小选择不同的布局方式")
                        .font(.caption)
                        .foregroundColor(.red)
                }
                
                // 自适应原理说明
                VStack(alignment: .leading, spacing: 10) {
                    Text("自定义View自适应原理：")
                        .font(.headline)
                        .foregroundColor(.blue)
                    
                    Group {
                        Text("✅ 默认自适应行为：")
                            .fontWeight(.semibold)
                        Text("  • SwiftUI View默认会适应父容器给的空间")
                        Text("  • 内部使用自适应视图（Text、Image等）会自动适应")
                        Text("  • 使用Spacer、maxWidth等会占用可用空间")
                        
                        Text("🔧 控制自适应的方法：")
                            .fontWeight(.semibold)
                            .padding(.top, 5)
                        Text("  • .frame() - 设置固定或最大尺寸")
                        Text("  • .fixedSize() - 让View按内容大小显示")
                        Text("  • GeometryReader - 获取实际可用空间")
                        Text("  • 条件布局 - 根据尺寸选择布局")
                        
                        Text("💡 最佳实践：")
                            .fontWeight(.semibold)
                            .padding(.top, 5)
                        Text("  • 优先使用SwiftUI内置的自适应特性")
                        Text("  • 使用GeometryReader进行精确控制")
                        Text("  • 设计响应式布局而不是固定尺寸")
                        Text("  • 测试不同屏幕尺寸的表现")
                    }
                    .font(.system(size: 14))
                    .padding(.leading, 10)
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
                
            }
            .padding()
        }
    }
}

// 1. 简单自适应卡片
struct SimpleCard: View {
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .fontWeight(.bold)
            
            Text(subtitle)
                .font(.caption)
                .foregroundColor(.gray)
                .fixedSize(horizontal: false, vertical: true)  // 允许垂直扩展
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)  // 占满可用宽度
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
    }
}

// 2. 固定尺寸卡片
struct FixedSizeCard: View {
    var body: some View {
        VStack {
            Image(systemName: "star.fill")
                .font(.largeTitle)
                .foregroundColor(.yellow)
            
            Text("固定尺寸")
                .font(.headline)
        }
        .frame(width: 120, height: 80)  // 固定尺寸
        .background(Color.yellow.opacity(0.2))
        .cornerRadius(12)
    }
}

// 3. 智能响应式卡片
struct ResponsiveCard: View {
    let title: String
    let content: String
    
    var body: some View {
        GeometryReader { geometry in
            let isCompact = geometry.size.width < 250
            
            if isCompact {
                // 紧凑布局
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: "doc.text.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                    
                    Text(title)
                        .font(.headline)
                        .fontWeight(.bold)
                    
                    Text(content)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
            } else {
                // 宽松布局
                HStack(spacing: 12) {
                    Image(systemName: "doc.text.fill")
                        .font(.largeTitle)
                        .foregroundColor(.blue)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.headline)
                            .fontWeight(.bold)
                        
                        Text(content)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    Spacer()
                }
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
            }
        }
        .frame(height: 80)
    }
}

// 4. 使用GeometryReader的View
struct GeometryAdaptiveView: View {
    var body: some View {
        GeometryReader { geometry in
            let itemCount = max(2, Int(geometry.size.width / 80))
            let itemWidth = (geometry.size.width - CGFloat(itemCount - 1) * 10) / CGFloat(itemCount)
            
            HStack(spacing: 10) {
                ForEach(0..<itemCount, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(hue: Double(i) * 0.15, saturation: 0.7, brightness: 0.8))
                        .frame(width: itemWidth)
                        .overlay(
                            Text("\(i + 1)")
                                .font(.headline)
                                .fontWeight(.bold)
                        )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color.purple.opacity(0.1))
        .cornerRadius(12)
    }
}

// 5. 动态网格View
struct DynamicGridView: View {
    var body: some View {
        GeometryReader { geometry in
            let columnCount = max(2, Int(geometry.size.width / 100))
            let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: columnCount)
            
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(0..<12) { i in
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(hue: Double(i) * 0.08, saturation: 0.6, brightness: 0.9))
                        .aspectRatio(1, contentMode: .fit)
                        .overlay(
                            Text("\(i + 1)")
                                .font(.caption)
                                .fontWeight(.bold)
                        )
                }
            }
            .padding(8)
        }
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
    }
}

// 6. 自适应形状View
struct AdaptiveShapeView: View {
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                let width = geometry.size.width
                let height = geometry.size.height
                
                // 绘制适应容器的波浪形
                path.move(to: CGPoint(x: 0, y: height/2))
                
                let waveCount = Int(width / 40)
                for i in 0...waveCount {
                    let x = CGFloat(i) * width / CGFloat(waveCount)
                    let y = height/2 + sin(Double(i) * 0.8) * height/4
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
            .stroke(
                LinearGradient(
                    colors: [.blue, .purple],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                style: StrokeStyle(lineWidth: 4, lineCap: .round)
            )
        }
        .background(Color.cyan.opacity(0.1))
        .cornerRadius(12)
    }
}

// 7. 条件布局View
struct ConditionalLayoutView: View {
    let data: [String]
    
    var body: some View {
        GeometryReader { geometry in
            if geometry.size.width < 200 {
                // 垂直布局
                VStack(spacing: 8) {
                    ForEach(data, id: \.self) { item in
                        itemView(item)
                    }
                }
                .padding(8)
            } else {
                // 水平布局
                HStack(spacing: 8) {
                    ForEach(data, id: \.self) { item in
                        itemView(item)
                    }
                }
                .padding(8)
            }
        }
        .background(Color.pink.opacity(0.1))
        .cornerRadius(12)
    }
    
    private func itemView(_ item: String) -> some View {
        Text(item)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.white)
            .cornerRadius(6)
            .shadow(radius: 1)
    }
}

struct CustomViewAdaptiveDemo_Previews: PreviewProvider {
    static var previews: some View {
        CustomViewAdaptiveDemo()
    }
}
