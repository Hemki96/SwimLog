import XCTest

@MainActor
final class Flow_SessionCRUDTests: XCTestCase {
    
    private var app: XCUIApplication!
    
    override func setUp() {
        super.setUp()
        
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--uitesting", "--reset-data"]
        app.launch()
    }
    
    override func tearDown() {
        app = nil
        super.tearDown()
    }
    
    // MARK: - Session Creation Flow Tests
    
    func testCreateSession_CompleteFlow_CreatesSessionSuccessfully() {
        // Given - Navigate to Sessions tab
        let sessionsTab = app.tabBars.buttons["Sessions"]
        XCTAssertTrue(sessionsTab.waitForExistence(timeout: 5.0))
        sessionsTab.tap()
        
        // When - Tap add button
        let addButton = app.navigationBars.buttons["plus"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5.0))
        addButton.tap()
        
        // Fill in session details
        let titleField = app.textFields["Session Title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 5.0))
        titleField.tap()
        titleField.typeText("UI Test Session")
        
        // Select team (if available)
        let teamPicker = app.buttons["Team Picker"]
        if teamPicker.exists {
            teamPicker.tap()
            
            let firstTeam = app.buttons.matching(identifier: "Team Option").firstMatch
            if firstTeam.exists {
                firstTeam.tap()
            }
        }
        
        // Set duration
        let durationField = app.textFields["Duration"]
        if durationField.exists {
            durationField.tap()
            durationField.clearAndTypeText("90")
        }
        
        // Save session
        let saveButton = app.buttons["Save"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5.0))
        saveButton.tap()
        
        // Then - Verify session appears in list
        let sessionCell = app.cells.containing(.staticText, identifier: "UI Test Session").firstMatch
        XCTAssertTrue(sessionCell.waitForExistence(timeout: 5.0), "New session should appear in list")
    }
    
    func testCreateSession_WithoutTitle_ShowsValidationError() {
        // Given
        let sessionsTab = app.tabBars.buttons["Sessions"]
        sessionsTab.tap()
        
        let addButton = app.navigationBars.buttons["plus"]
        addButton.tap()
        
        // When - Try to save without title
        let saveButton = app.buttons["Save"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5.0))
        saveButton.tap()
        
        // Then - Should show validation error
        let errorAlert = app.alerts.firstMatch
        XCTAssertTrue(errorAlert.waitForExistence(timeout: 3.0), "Should show validation error")
        
        let okButton = errorAlert.buttons["OK"]
        if okButton.exists {
            okButton.tap()
        }
    }
    
    // MARK: - Session Reading Flow Tests
    
    func testViewSession_FromList_ShowsSessionDetails() {
        // Given - Create a session first
        createTestSession(title: "Test Session Details")
        
        // When - Tap on session in list
        let sessionCell = app.cells.containing(.staticText, identifier: "Test Session Details").firstMatch
        XCTAssertTrue(sessionCell.waitForExistence(timeout: 5.0))
        sessionCell.tap()
        
        // Then - Should navigate to session detail view
        let sessionDetailView = app.scrollViews.firstMatch
        XCTAssertTrue(sessionDetailView.waitForExistence(timeout: 5.0))
        
        // Verify session title is displayed
        let titleText = app.staticTexts["Test Session Details"]
        XCTAssertTrue(titleText.exists, "Session title should be displayed")
        
        // Verify basic session information is present
        let durationLabel = app.staticTexts.containing(.staticText, identifier: "Dauer").firstMatch
        XCTAssertTrue(durationLabel.exists, "Duration information should be displayed")
    }
    
    func testSessionsList_WithMultipleSessions_DisplaysAllSessions() {
        // Given - Create multiple sessions
        let sessionTitles = ["Session 1", "Session 2", "Session 3"]
        
        for title in sessionTitles {
            createTestSession(title: title)
        }
        
        // When - Navigate to sessions list
        let sessionsTab = app.tabBars.buttons["Sessions"]
        sessionsTab.tap()
        
        // Then - All sessions should be visible
        for title in sessionTitles {
            let sessionCell = app.cells.containing(.staticText, identifier: title).firstMatch
            XCTAssertTrue(sessionCell.waitForExistence(timeout: 5.0), "Session '\(title)' should be visible")
        }
    }
    
    // MARK: - Session Update Flow Tests
    
    func testEditSession_UpdateTitle_SavesChanges() {
        // Given - Create and navigate to session
        createTestSession(title: "Original Title")
        
        let sessionCell = app.cells.containing(.staticText, identifier: "Original Title").firstMatch
        sessionCell.tap()
        
        // When - Edit session
        let editButton = app.buttons["Edit"]
        if editButton.waitForExistence(timeout: 5.0) {
            editButton.tap()
        } else {
            // Try navigation bar edit button
            let navEditButton = app.navigationBars.buttons["Edit"]
            XCTAssertTrue(navEditButton.waitForExistence(timeout: 5.0))
            navEditButton.tap()
        }
        
        // Update title
        let titleField = app.textFields["Session Title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 5.0))
        titleField.tap()
        titleField.clearAndTypeText("Updated Title")
        
        // Save changes
        let saveButton = app.buttons["Save"]
        saveButton.tap()
        
        // Then - Navigate back and verify changes
        let backButton = app.navigationBars.buttons.firstMatch
        if backButton.exists {
            backButton.tap()
        }
        
        let updatedCell = app.cells.containing(.staticText, identifier: "Updated Title").firstMatch
        XCTAssertTrue(updatedCell.waitForExistence(timeout: 5.0), "Session title should be updated")
        
        // Verify old title is gone
        let originalCell = app.cells.containing(.staticText, identifier: "Original Title").firstMatch
        XCTAssertFalse(originalCell.exists, "Original title should no longer exist")
    }
    
    // MARK: - Session Deletion Flow Tests
    
    func testDeleteSession_SwipeToDelete_RemovesSession() {
        // Given - Create session
        createTestSession(title: "Session to Delete")
        
        let sessionsTab = app.tabBars.buttons["Sessions"]
        sessionsTab.tap()
        
        // When - Swipe to delete
        let sessionCell = app.cells.containing(.staticText, identifier: "Session to Delete").firstMatch
        XCTAssertTrue(sessionCell.waitForExistence(timeout: 5.0))
        
        sessionCell.swipeLeft()
        
        let deleteButton = app.buttons["Delete"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 3.0))
        deleteButton.tap()
        
        // Confirm deletion if needed
        let confirmButton = app.alerts.buttons["Delete"]
        if confirmButton.waitForExistence(timeout: 2.0) {
            confirmButton.tap()
        }
        
        // Then - Session should be removed
        XCTAssertFalse(sessionCell.waitForExistence(timeout: 2.0), "Session should be deleted from list")
    }
    
    func testDeleteSession_FromDetailView_RemovesSession() {
        // Given - Create and navigate to session
        createTestSession(title: "Session to Delete from Detail")
        
        let sessionCell = app.cells.containing(.staticText, identifier: "Session to Delete from Detail").firstMatch
        sessionCell.tap()
        
        // When - Delete from detail view
        let moreButton = app.buttons["More"]
        if moreButton.waitForExistence(timeout: 5.0) {
            moreButton.tap()
            
            let deleteAction = app.buttons["Delete Session"]
            XCTAssertTrue(deleteAction.waitForExistence(timeout: 3.0))
            deleteAction.tap()
        } else {
            // Try alternative delete button
            let deleteButton = app.buttons["Delete"]
            XCTAssertTrue(deleteButton.waitForExistence(timeout: 5.0))
            deleteButton.tap()
        }
        
        // Confirm deletion
        let confirmButton = app.alerts.buttons["Delete"]
        if confirmButton.waitForExistence(timeout: 3.0) {
            confirmButton.tap()
        }
        
        // Then - Should navigate back to list
        let sessionsList = app.navigationBars["Trainingseinheiten"]
        XCTAssertTrue(sessionsList.waitForExistence(timeout: 5.0), "Should navigate back to sessions list")
        
        // Verify session is removed
        let deletedCell = app.cells.containing(.staticText, identifier: "Session to Delete from Detail").firstMatch
        XCTAssertFalse(deletedCell.exists, "Session should be deleted")
    }
    
    // MARK: - Session Duplication Flow Tests
    
    func testDuplicateSession_FromDetailView_CreatesNewSession() {
        // Given - Create and navigate to session
        createTestSession(title: "Session to Duplicate")
        
        let sessionCell = app.cells.containing(.staticText, identifier: "Session to Duplicate").firstMatch
        sessionCell.tap()
        
        // When - Duplicate session
        let moreButton = app.buttons["More"]
        if moreButton.waitForExistence(timeout: 5.0) {
            moreButton.tap()
            
            let duplicateAction = app.buttons["Duplicate Session"]
            XCTAssertTrue(duplicateAction.waitForExistence(timeout: 3.0))
            duplicateAction.tap()
        } else {
            // Try alternative duplicate button
            let duplicateButton = app.buttons["Duplicate"]
            if duplicateButton.waitForExistence(timeout: 5.0) {
                duplicateButton.tap()
            }
        }
        
        // Navigate back to list
        let backButton = app.navigationBars.buttons.firstMatch
        if backButton.exists {
            backButton.tap()
        }
        
        // Then - Should see both original and duplicate
        let originalCell = app.cells.containing(.staticText, identifier: "Session to Duplicate").firstMatch
        let duplicateCell = app.cells.containing(.staticText, identifier: "Session to Duplicate (Kopie)").firstMatch
        
        XCTAssertTrue(originalCell.exists, "Original session should still exist")
        XCTAssertTrue(duplicateCell.waitForExistence(timeout: 5.0), "Duplicate session should be created")
    }
    
    // MARK: - Search and Filter Flow Tests
    
    func testSearchSessions_WithQuery_FiltersResults() {
        // Given - Create sessions with different titles
        createTestSession(title: "Freestyle Training")
        createTestSession(title: "Backstroke Practice")
        createTestSession(title: "Sprint Workout")
        
        let sessionsTab = app.tabBars.buttons["Sessions"]
        sessionsTab.tap()
        
        // When - Search for "freestyle"
        let searchField = app.searchFields.firstMatch
        if searchField.waitForExistence(timeout: 5.0) {
            searchField.tap()
            searchField.typeText("freestyle")
        } else {
            // Try alternative search field
            let searchBar = app.textFields["Sessions durchsuchen..."]
            XCTAssertTrue(searchBar.waitForExistence(timeout: 5.0))
            searchBar.tap()
            searchBar.typeText("freestyle")
        }
        
        // Then - Only matching session should be visible
        let freestyleCell = app.cells.containing(.staticText, identifier: "Freestyle Training").firstMatch
        let backstrokeCell = app.cells.containing(.staticText, identifier: "Backstroke Practice").firstMatch
        let sprintCell = app.cells.containing(.staticText, identifier: "Sprint Workout").firstMatch
        
        XCTAssertTrue(freestyleCell.waitForExistence(timeout: 3.0), "Matching session should be visible")
        XCTAssertFalse(backstrokeCell.exists, "Non-matching session should be hidden")
        XCTAssertFalse(sprintCell.exists, "Non-matching session should be hidden")
    }
    
    // MARK: - Helper Methods
    
    private func createTestSession(title: String) {
        let sessionsTab = app.tabBars.buttons["Sessions"]
        if !sessionsTab.isSelected {
            sessionsTab.tap()
        }
        
        let addButton = app.navigationBars.buttons["plus"]
        addButton.tap()
        
        let titleField = app.textFields["Session Title"]
        titleField.tap()
        titleField.typeText(title)
        
        let saveButton = app.buttons["Save"]
        saveButton.tap()
        
        // Wait for navigation back to list
        let sessionsList = app.navigationBars["Trainingseinheiten"]
        _ = sessionsList.waitForExistence(timeout: 5.0)
    }
}

// MARK: - XCUIElement Extensions

extension XCUIElement {
    func clearAndTypeText(_ text: String) {
        guard let stringValue = self.value as? String else {
            XCTFail("Tried to clear and type text on a non-string value")
            return
        }
        
        self.tap()
        
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        self.typeText(deleteString)
        self.typeText(text)
    }
}
