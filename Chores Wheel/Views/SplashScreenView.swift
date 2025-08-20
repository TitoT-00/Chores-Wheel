import SwiftUI

struct SplashScreenView: View {
    @State private var isActive = false
    @State private var size = 0.8
    @State private var opacity = 0.5
    
    // Shared view model
    @ObservedObject var viewModel: ChoreViewModel
    
    var body: some View {
        if isActive {
            MainTabView(viewModel: viewModel)
        } else {
            ZStack {
                Color("SplashBackground")
                    .ignoresSafeArea()
                
                VStack {
                    VStack {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 180, height: 180)
                            
                            Image(systemName: "checkmark.circle")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 100, height: 100)
                                .foregroundColor(Color("SplashBackground"))
                        }
                        .padding()
                        
                        Text("Chores Wheel")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .scaleEffect(size)
                    .opacity(opacity)
                    .onAppear {
                        withAnimation(.easeIn(duration: 1.2)) {
                            self.size = 1.0
                            self.opacity = 1.0
                        }
                    }
                }
                .onAppear {
                    // Simulate loading time and then transition to main app
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        withAnimation {
                            self.isActive = true
                        }
                    }
                }
            }
        }
    }
}

struct SplashScreenView_Previews: PreviewProvider {
    static var previews: some View {
        SplashScreenView(viewModel: ChoreViewModel())
    }
}
