import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = DogViewModel()
    @StateObject private var notificationViewModel = NotificationViewModel()
    @State private var likeAnimation = false
    @State private var dislikeAnimation = false
    @State private var breedNameAnimation = false
    @State private var pictureAnimation = false
    @State private var imageScale: CGFloat = 1.0
    @State private var currentDogImageURL: URL?
    @State private var printImageURL = false
    @State private var zoom: CGFloat = 1.0
    @State private var translation: CGSize = .zero
    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    Spacer()
                    Text(viewModel.breedName)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .padding()
                        .background(Color.blue.opacity(0.3))
                        .cornerRadius(10)
                        .scaleEffect(breedNameAnimation ? 1.5 : 1)
                        .onTapGesture {
                            breedNameAnimation.toggle()
                        }
                    Spacer()
                    if let dogImageURL = viewModel.dogImageURL {
                        AsyncImage(url: dogImageURL) { image in
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: .infinity, maxHeight: 400)
                                .cornerRadius(20)
                                .shadow(radius: 10)
                                .scaleEffect(zoom)
                                .offset(translation)
                                .gesture(
                                    DragGesture()
                                        .onChanged { gesture in
                                            self.translation = gesture.translation
                                            
                                        }
                                        .onEnded { value in
                                            if value.translation.width > 100 {
                                                withAnimation {
                                                    likeAnimation.toggle()
                                                } completion: {
                                                    likeAnimation.toggle()
                                                    viewModel.likeAction()
                                                }
                                            } else if value.translation.width < -100 {
                                                withAnimation {
                                                    dislikeAnimation.toggle()
                                                } completion: {
                                                    dislikeAnimation.toggle()
                                                    viewModel.dislikeAction()
                                                }
                                            }
                                            self.translation = .zero
                                        }
                                )
                                .gesture(
                                    MagnifyGesture()
                                        .onChanged { gesture in
                                            self.zoom = gesture.magnification
                                        }
                                        .onEnded { _ in
                                            withAnimation(.linear) {
                                                self.zoom = 1.0
                                            }
                                        }
                                )
                                .onLongPressGesture(minimumDuration: 1.5) {
                                    withAnimation(.linear) {
                                        likeAnimation.toggle()
                                    } completion: {
                                        likeAnimation.toggle()
                                        viewModel.likeAction()
                                    }
                                }
                                .onTapGesture {
                                    printImageURL.toggle()
                                    print(dogImageURL)
                                }
                                .scaleEffect(imageScale)
                                .onAppear {
                                    withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                                        imageScale = 1.0
                                    }
                                }
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(width: 300, height: 400)
                    } else {
                        ProgressView()
                    }
                    
                    Spacer()
                    HStack {
                        Button(action: {
                            withAnimation {
                                dislikeAnimation.toggle()
                            } completion: {
                                dislikeAnimation.toggle()
                                viewModel.dislikeAction()
                            }
                        }) {
                            Image(systemName: "hand.thumbsdown")
                                .font(.system(size: 50))
                                .symbolEffect(.wiggle , value: dislikeAnimation)
                                .foregroundStyle(dislikeAnimation ? .red : .blue)
                        }
                        .padding()
                        Button(action: {
                            withAnimation {
                                likeAnimation.toggle()
                                
                            } completion: {
                                likeAnimation.toggle()
                                viewModel.likeAction()
                            }
                        }) {
                            Image(systemName: "hand.thumbsup")
                                .font(.system(size: 50))
                                .symbolEffect(.rotate, value: likeAnimation)
                                .foregroundStyle(likeAnimation ? .green : .blue)
                        }
                        .padding()
                    }
                }
                if likeAnimation == true {
                    Color.green.opacity(0.4)
                        .ignoresSafeArea()
                    VStack {
                        Text("Like")
                            .border(.black, width: 5)
                            .bold()
                            .font(.system(size: 135))
                            .font(.largeTitle)
                            .foregroundStyle(Color(red: 0.0, green: 0.6, blue: 0.0))
                        Spacer()
                    }
                    .animation(.easeInOut(duration: 0.2), value: likeAnimation)
                }
                if dislikeAnimation == true {
                    Color.red.opacity(0.4)
                        .ignoresSafeArea()
                    VStack {
                        Text("Nope")
                            .border(.black, width: 5)
                            .bold()
                            .font(.system(size: 135))
                            .font(.largeTitle)
                            .foregroundStyle(.red)
                        Spacer()
                        
                    }
                    .animation(.easeInOut(duration: 0.2), value: dislikeAnimation)
                }
            }
            .toolbar {
                if !self.notificationViewModel.notificationsAllowed {
                    Button("Benachrichtigung erlauben", systemImage: "bell.fill") {
                        self.notificationViewModel.requestNotificationAuth()
                    }
                }
            }
        }
        .onAppear {
            if currentDogImageURL == nil { // Stelle sicher, dass wir nur laden, wenn noch keine URL gesetzt ist
                viewModel.fetchRandomDogImage()
            }
        }
        .onChange(of: viewModel.dogImageURL) { _, newURL in
            if currentDogImageURL == nil && newURL != nil {
                currentDogImageURL = newURL // Setze die erste URL, wenn sie geladen wurde
            } else if let newURL = newURL {
                withAnimation {
                    imageScale = 0.01
                } completion: {
                    currentDogImageURL = newURL
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                        imageScale = 1.0
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
