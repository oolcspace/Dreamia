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
