import XCTest

final class SwimLogProUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    // MARK: - Test App Launch and Session Creation
    
    func testAppLaunchAndSessionCreation() throws {
        // Given: App is launched
        
        // When: App starts, it should show the session list
        XCTAssertTrue(app.navigationBars["Einheiten"].exists, "App should show 'Einheiten' navigation bar")
        
        // Then: Plus button should be available to create new session
        let plusButton = app.buttons["plus"]
        XCTAssertTrue(plusButton.exists, "Plus button should be available")
        
        // When: Tap plus button to create new session
        plusButton.tap()
        
        // Then: Should navigate to session detail view
        XCTAssertTrue(app.navigationBars["Einheit"].exists, "Should navigate to session detail view")
        
        // Verify session detail form elements exist
        XCTAssertTrue(app.datePickers["Datum"].exists, "Date picker should be available")
        XCTAssertTrue(app.pickers["Becken"].exists, "Pool type picker should be available")
        XCTAssertTrue(app.steppers["Dauer: 90 min"].exists, "Duration stepper should be available")
        XCTAssertTrue(app.steppers["RPE: 0"].exists, "RPE stepper should be available")
        XCTAssertTrue(app.textFields["Notizen"].exists, "Notes text field should be available")
    }
    
    // MARK: - Test Session Creation and Set Addition
    
    func testSessionCreationAndSetAddition() throws {
        // Given: App is launched and we're in session list
        
        // When: Create a new session
        app.buttons["plus"].tap()
        
        // Then: Should be in session detail view
        XCTAssertTrue(app.navigationBars["Einheit"].exists, "Should be in session detail view")
        
        // When: Navigate to Sets
        app.buttons["Sets"].tap()
        
        // Then: Should be in sets list view
        XCTAssertTrue(app.navigationBars["Sets"].exists, "Should navigate to sets list view")
        
        // When: Add a new set
        app.buttons["plus"].tap()
        
        // Then: Should be in set editor view
        XCTAssertTrue(app.navigationBars["Set-Editor"].exists, "Should navigate to set editor view")
        
        // Verify set editor form elements exist
        XCTAssertTrue(app.steppers["Reihenfolge: 1"].exists, "Order stepper should be available")
        XCTAssertTrue(app.steppers["Wdh.: 8"].exists, "Reps stepper should be available")
        XCTAssertTrue(app.steppers["Distanz: 50"].exists, "Distance stepper should be available")
        XCTAssertTrue(app.pickers["Lage"].exists, "Stroke picker should be available")
        XCTAssertTrue(app.pickers["Intensität"].exists, "Intensity picker should be available")
        XCTAssertTrue(app.textFields["Pace (z.B. 3:00/200)"].exists, "Pace text field should be available")
        XCTAssertTrue(app.textFields["Pause/Rest (z.B. :15 / 1:00)"].exists, "Rest text field should be available")
        XCTAssertTrue(app.textFields["Equipment (Komma-getrennt)"].exists, "Equipment text field should be available")
        XCTAssertTrue(app.textFields["Beschreibung"].exists, "Description text field should be available")
    }
    
    // MARK: - Test Set Creation and Verification
    
    func testSetCreationAndVerification() throws {
        // Given: App is launched and we're in sets list
        
        // When: Navigate through the workflow
        app.buttons["plus"].tap() // Create session
        app.buttons["Sets"].tap() // Go to sets
        app.buttons["plus"].tap() // Add set
        
        // Then: Should be in set editor
        XCTAssertTrue(app.navigationBars["Set-Editor"].exists, "Should be in set editor")
        
        // When: Navigate back to sets list
        app.navigationBars["Set-Editor"].buttons["Sets"].tap()
        
        // Then: Should be back in sets list
        XCTAssertTrue(app.navigationBars["Sets"].exists, "Should be back in sets list")
        
        // And: The newly created set should be visible
        // Note: The set should show "#1  8×50 FR" format
        let setText = app.staticTexts["#1  8×50 FR"]
        XCTAssertTrue(setText.exists, "Newly created set should be visible in list")
        
        // Verify set details are shown
        let setDetails = app.staticTexts["A2  Rest -  Pace -"]
        XCTAssertTrue(setDetails.exists, "Set details should be visible")
    }
    
    // MARK: - Test Navigation Flow
    
    func testNavigationFlow() throws {
        // Given: App is launched
        
        // When: Navigate through the complete workflow
        app.buttons["plus"].tap() // Create session
        app.buttons["Sets"].tap() // Go to sets
        app.buttons["plus"].tap() // Add set
        
        // Then: Should be able to navigate back
        app.navigationBars["Set-Editor"].buttons["Sets"].tap() // Back to sets
        app.navigationBars["Sets"].buttons["Einheit"].tap() // Back to session
        app.navigationBars["Einheit"].buttons["Einheiten"].tap() // Back to session list
        
        // And: Should be back at the main session list
        XCTAssertTrue(app.navigationBars["Einheiten"].exists, "Should be back at session list")
    }
    
    // MARK: - Test Form Interactions
    
    func testFormInteractions() throws {
        // Given: App is launched and we're in session detail
        
        // When: Create a new session
        app.buttons["plus"].tap()
        
        // Then: Should be able to interact with form elements
        let durationStepper = app.steppers["Dauer: 90 min"]
        XCTAssertTrue(durationStepper.exists, "Duration stepper should be available")
        
        let rpeStepper = app.steppers["RPE: 0"]
        XCTAssertTrue(rpeStepper.exists, "RPE stepper should be available")
        
        let notesField = app.textFields["Notizen"]
        XCTAssertTrue(notesField.exists, "Notes field should be available")
        
        // When: Interact with form elements
        notesField.tap()
        notesField.typeText("Test Session")
        
        // Then: Text should be entered
        XCTAssertEqual(notesField.value as? String, "Test Session", "Notes should be entered correctly")
    }
    
    // MARK: - Test Accessibility
    
    func testAccessibility() throws {
        // Given: App is launched
        
        // When: App is running
        
        // Then: Main navigation should be accessible
        let einheitenNav = app.navigationBars["Einheiten"]
        XCTAssertTrue(einheitenNav.exists, "Main navigation should be accessible")
        
        // And: Plus button should be accessible
        let plusButton = app.buttons["plus"]
        XCTAssertTrue(plusButton.exists, "Plus button should be accessible")
        XCTAssertTrue(plusButton.isEnabled, "Plus button should be enabled")
    }
}
