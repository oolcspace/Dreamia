import SwiftUI
import SwiftUI

struct Note: View {
    let id: Int
    let text: String
    @Binding var selectedId: Int?
    
    var isSelected: Bool {
        selectedId == id
    }
    
    var body: some View {
        GeometryReader { geometry in
            let centerX = geometry.size.width / 2
            let centerY = geometry.size.height / 2
            ZStack {
                
                // 荧光边缘效果 - 只在选中时显示
                if isSelected {
                    ZStack {
                        // 矩形荧光边缘
                        Path { path in
                            path.addRect(CGRect(x: 360, y: 85, width: 75, height: 400))
                        }
                        .stroke(Color.cyan, lineWidth: 8)
                        .blur(radius: 6)
                        .opacity(0.8)
                        
                        Path { path in
                            path.addRect(CGRect(x: 360, y: 85, width: 75, height: 400))
                        }
                        .stroke(Color.white, lineWidth: 2)
                        .blur(radius: 2)
                        
                        // 椭圆荧光边缘
                        Path { path in
                            path.addEllipse(in: CGRect(x: 340, y: 55, width: 60, height: 60))
                        }
                        .stroke(Color.cyan, lineWidth: 6)
                        .blur(radius: 4)
                        .opacity(0.8)
                        
                        Path { path in
                            path.addEllipse(in: CGRect(x: 340, y: 55, width: 60, height: 60))
                        }
                        .stroke(Color.white, lineWidth: 1)
                        .blur(radius: 1)
                        
                        Path { path in
                            path.addEllipse(in: CGRect(x: 395, y: 55, width: 60, height: 60))
                        }
                        .stroke(Color.cyan, lineWidth: 6)
                        .blur(radius: 4)
                        .opacity(0.8)
                        
                        Path { path in
                            path.addEllipse(in: CGRect(x: 395, y: 55, width: 60, height: 60))
                        }
                        .stroke(Color.white, lineWidth: 1)
                        .blur(radius: 1)
                        
                        Path { path in
                            path.addEllipse(in: CGRect(x: 368, y: 34, width: 60, height: 60))
                        }
                        .stroke(Color.cyan, lineWidth: 6)
                        .blur(radius: 4)
                        .opacity(0.8)
                        
                        Path { path in
                            path.addEllipse(in: CGRect(x: 368, y: 34, width: 60, height: 60))
                        }
                        .stroke(Color.white, lineWidth: 1)
                        .blur(radius: 1)
                    }
                    .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: isSelected)
                }
                
                // 原始图形
                ZStack {
                    // Shape 1: 矩形 (Z-Index: 1)
                    Path { path in
                        path.addRect(CGRect(x: 360, y: 85, width: 75, height: 400))
                    }
                    .fill(ImagePaint(
                        image: Image("wood"),
                        sourceRect: CGRect(x: 0, y: 0, width: 1, height: 1),
                        scale: 0.5
                    ))
                    
                    // Shape 2: 椭圆 (Z-Index: 1)
                    Path { path in
                        path.addEllipse(in: CGRect(x: 340, y: 55, width: 60, height: 60))
                    }
                    .fill(ImagePaint(
                        image: Image("wood"),
                        sourceRect: CGRect(x: 0, y: 0, width: 1, height: 1),
                        scale: 0.3
                    ))
                    
                    // Shape 3: 椭圆 (Z-Index: 3)
                    Path { path in
                        path.addEllipse(in: CGRect(x: 395, y: 55, width: 60, height: 60))
                    }
                    .fill(ImagePaint(
                        image: Image("wood"),
                        sourceRect: CGRect(x: 0, y: 0, width: 1, height: 1),
                        scale: 0.3
                    ))
                    
                    // Shape 4: 椭圆 (Z-Index: 4)
                    Path { path in
                        path.addEllipse(in: CGRect(x: 368, y: 34, width: 60, height: 60))
                    }
                    .fill(ImagePaint(
                        image: Image("wood"),
                        sourceRect: CGRect(x: 0, y: 0, width: 1, height: 1),
                        scale: 0.3
                    ))
                    
                    // Shape 5: 文字 (Z-Index: 6)
                    Text(text)
                        .foregroundColor(.black)
                        .position(x: 395, y: 75)
                
                }
                .brightness(isSelected ? 0.05 : 0) // 选中时稍微变亮
            }
        }
        .frame(width: 800, height: 600)
        // 选中时的轻微移动和缩放
        .offset(x: isSelected ? 5 : 0, y: isSelected ? -5 : 0)
        .scaleEffect(isSelected ? 1.02 : 1.0)
        // 点击手势
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.3)) {
                selectedId = (selectedId == id) ? nil : id
            }
        }
        // 动画过渡
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isSelected)
    }
}

struct BucketPath: View {
    var body: some View {
        GeometryReader { geometry in
            let centerX = geometry.size.width / 2
            let centerY = geometry.size.height / 2
            ZStack {
            
            // Shape 1: 矩形 (Z-Index: 1)
            Path { path in
                path.addRect(CGRect(x: 308, y: 74, width: 0, height: 0))
            }
                .fill(Color.blue.opacity(1))
            
            // Shape 2: 合并形状 (union) (Z-Index: 1)
            // 矩形 并集 椭圆
            // 矩形 并集 椭圆
            Path { path in
                let pathA = Path { path in
                path.addRect(CGRect(x: 280, y: 210, width: 240, height: 240))
            }
                let pathB = Path { path in
                path.addEllipse(in: CGRect(x: 280, y: 413, width: 240, height: 70))
            }
                path.addPath(pathA.union(pathB))
            }
//                .fill(Color.red.opacity(1))
            .fill(ImagePaint(
                image: Image("star"), // 替换为你的图片名称
                sourceRect: CGRect(x: 0, y: 0, width: 1, height: 1),
                scale: 0.7
            ))
            // Shape 3: 合并形状 (subtract) (Z-Index: 3)
            // (椭圆 并集 矩形) 差集 椭圆
            // (椭圆 并集 矩形) 差集 椭圆
            Path { path in
                let pathA = Path { path in
                    let pathA = Path { path in
                path.addEllipse(in: CGRect(x: 280, y: 183, width: 240, height: 50))
            }
                    let pathB = Path { path in
                path.addRect(CGRect(x: 280, y: 183, width: 240, height: 25))
            }
                    path.addPath(pathA.union(pathB))
                }
                let pathB = Path { path in
                path.addEllipse(in: CGRect(x: 281, y: 155, width: 240, height: 50))
            }
                path.addPath(pathA.subtracting(pathB))
            }
                .fill(Color(red: 0.2, green: 0.2, blue: 0.2))
            
            // Shape 4: 椭圆 (Z-Index: 4)
            Path { path in
                path.addEllipse(in: CGRect(x: 280, y: 156, width: 240, height: 50))
            }
                .fill(Color.black.opacity(1))
            }
        }
        .frame(width: 800, height: 600)
    }
}

struct BucketPath_Previews: PreviewProvider {
    
    static var previews: some View {
        Bucket_note(isSignSelected: .constant(false))

    }
}
struct BucketTopPath: View {
    var body: some View {
        GeometryReader { geometry in
            let centerX = geometry.size.width / 2
            let centerY = geometry.size.height / 2
            ZStack {
            
           
            
            // Shape 4: 椭圆 (Z-Index: 4)
            Path { path in
                path.addEllipse(in: CGRect(x: 280, y: 156, width: 240, height: 50))
            }
                .fill(Color.black.opacity(1))
            }
        }
        .frame(width: 800, height: 600)
    }
}
struct BucketFrontPath: View{
    var body: some View {
        GeometryReader { geometry in
            let centerX = geometry.size.width / 2
            let centerY = geometry.size.height / 2
            ZStack {
            
            // Shape 1: 矩形 (Z-Index: 1)
            Path { path in
                path.addRect(CGRect(x: 308, y: 74, width: 0, height: 0))
            }
                .fill(Color.blue.opacity(1))
            
            // Shape 2: 合并形状 (union) (Z-Index: 1)
            // 矩形 并集 椭圆
            // 矩形 并集 椭圆
            Path { path in
                let pathA = Path { path in
                path.addRect(CGRect(x: 280, y: 210, width: 240, height: 240))
            }
                let pathB = Path { path in
                path.addEllipse(in: CGRect(x: 280, y: 413, width: 240, height: 70))
            }
                path.addPath(pathA.union(pathB))
            }
//                .fill(Color.red.opacity(1))
            .fill(ImagePaint(
                image: Image("star"), // 替换为你的图片名称
                sourceRect: CGRect(x: 0, y: 0, width: 1, height: 1),
                scale: 0.7
            ))
            // Shape 3: 合并形状 (subtract) (Z-Index: 3)
            // (椭圆 并集 矩形) 差集 椭圆
            // (椭圆 并集 矩形) 差集 椭圆
            Path { path in
                let pathA = Path { path in
                    let pathA = Path { path in
                path.addEllipse(in: CGRect(x: 280, y: 183, width: 240, height: 50))
            }
                    let pathB = Path { path in
                path.addRect(CGRect(x: 280, y: 183, width: 240, height: 25))
            }
                    path.addPath(pathA.union(pathB))
                }
                let pathB = Path { path in
                path.addEllipse(in: CGRect(x: 281, y: 155, width: 240, height: 50))
            }
                path.addPath(pathA.subtracting(pathB))
            }
                .fill(Color(red: 0.2, green: 0.2, blue: 0.2))
            
            // Shape 4: 椭圆 (Z-Index: 4)

            }
        }
        .frame(width: 800, height: 600)
    }
}
struct Bucket_note:View{
    
    @State private var selectedPathId: Int? = nil
    @Binding var isSignSelected: Bool // 新增：与父视图的选中状态绑定
    
    var body:some View{
        
        ZStack{
            BucketTopPath()
            Note(id: 1, text:"事业",selectedId: $selectedPathId)
                .scaleEffect(0.7)
                .rotationEffect(.degrees(15))
                .offset(x: 20, y: -40)
                .zIndex(selectedPathId == 1 ? 10 : 1) //
            Note(id: 2, text:"随机",selectedId: $selectedPathId)
                .scaleEffect(0.7)
                .rotationEffect(.degrees(0))
                .offset(x: 0, y: -40)
                .zIndex(selectedPathId == 2 ? 10 : 1) // 修复：应该是 id == 2
            Note(id: 3, text:"爱情",selectedId: $selectedPathId)
                .scaleEffect(0.7)
                .rotationEffect(.degrees(-15))
                .offset(x: -40, y: -40)
                .zIndex(selectedPathId == 3 ? 10 : 1) // 修复：应该是 id == 3
            BucketFrontPath().zIndex(100)
        }
        .onChange(of: selectedPathId) { newValue in
            // 当签的选中状态变化时，更新父视图的 selected 状态
            withAnimation(.easeInOut(duration: 0.3)) {
                isSignSelected = (newValue != nil)
            }
        }
    }
    
}
