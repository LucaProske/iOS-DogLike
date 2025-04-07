//
//  DogViewModelTesting.swift
//  DogLikeTests
//
//  Created by Luca Proske on 07.04.25.
//

import Testing
@testable import DogLike

@MainActor
struct DogViewModelTesting {
    let dogViewModel = DogViewModel()
    
    @Test func greetingsTest() async throws {
        let name = "Angelica"
        let expectedGreeting = "Welcome to DogLike, \(name)!"
        
        #expect(dogViewModel.greeting(name: name) == expectedGreeting)
    }
    @Test func extractBreedNameTest() async throws {
        let urlString = "https://images.dog.ceo/breeds/labrador/n02113023_2330.jpg"
        let expectedBreed = "labrador"
        let actualBreed = dogViewModel.extractBreedName(from: urlString)
        #expect(actualBreed == expectedBreed)
        
    }
    @Test func testExtractBreedName() {
        let urlString = "https://images.dog.ceo/n02113023_2330.jpg"
        let actualBreed = dogViewModel.extractBreedName(from: urlString)
        #expect(actualBreed == nil)
    }
}
