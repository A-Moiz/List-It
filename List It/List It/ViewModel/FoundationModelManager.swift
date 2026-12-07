//
//  FoundationModelManager.swift
//  List It
//
//  Created by Abdul Moiz on 28/10/2026.
//

import Foundation
import FoundationModels

@available(iOS 26.0, *)
@Observable
class FoundationModelManager {
    var aiResponse: String = ""
    var isGenerating: Bool = false
    var errorMessage: String? = nil
    private let session = LanguageModelSession()
    
    // MARK: - General Content Generation
    func generateSmartContent(for userInput: String, mode: AIFeatureMode) async {
        guard !userInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        await setGeneratingState(true)
        
        let prompt: String
        switch mode {
        case .breakdown:
            prompt = makeBreakdownPrompt(for: userInput)
        case .planner:
            prompt = makePlannerPrompt(for: userInput)
        default:
            prompt = userInput
        }
        
        await executeSession(with: prompt)
    }
    
    private func makeBreakdownPrompt(for input: String) -> String {
        """
        You are a smart productivity assistant. Break down the following task or request into a logical, sequential, step-by-step list of actionable items.
        
        CRITICAL RULES:
        1. Format each step starting strictly with "- " followed by the task (e.g., "- Example subtask").
        2. Do NOT add any introduction text, conclusion text, or conversational filler.
        3. Keep each subtask concise, clear, and actionable.
        4. Provide between 3 to 7 logical steps.
        
        User Request: \(input)
        Breakdown:
        """
    }
    
    private func makePlannerPrompt(for input: String) -> String {
        """
        You are an expert master planner and specialized coach. Create an exhaustive, comprehensive, deep planner layout answering the user's request.
        
        CRITICAL RULES:
        1. Format using clean structure with explicit clear section headers (e.g., "### PHASE 1", "### EXERCISE ROUTINE").
        2. Use clear sub-bullets starting with "- " for specific execution protocols, sets, reps, or granular time indicators.
        3. Provide full context: do not just summarize high-level goals. Build the actual schedule, exact routines, or full action guidelines required.
        4. Do NOT include conversational filler, intro pleasantries, or outro sentences. Start directly with the structured plan.
        
        User Request: \(input)
        Deep Plan:
        """
    }
    
    // MARK: - Description Transformation Functions
    func rewriteDescriptionAsList(_ description: String) async {
        let targetText = description.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !targetText.isEmpty else { return }
        
        await setGeneratingState(true)
        
        let prompt = """
        Rewrite the following text so that it is entirely formatted in a clean bulleted list layout. Do not include conversational filler.
        
        Original Text:
        \(targetText)
        
        Formatted List:
        """
        
        await executeSession(with: prompt)
    }
    
    func refineDescription(_ description: String) async {
        let targetText = description.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !targetText.isEmpty else { return }
        
        await setGeneratingState(true)
        
        let prompt = """
        Polish and refine the grammar, tone, and clarity of the following text while strictly preserving its original format and structure. Do not add intro/outro filler.
        
        Original Text:
        \(targetText)
        
        Polished Text:
        """
        
        await executeSession(with: prompt)
    }
    
    func processCustomPrompt(_ description: String, customPrompt: String) async {
        let targetText = description.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !targetText.isEmpty else { return }
        
        await setGeneratingState(true)
        
        let prompt = """
        \(customPrompt)
        
        Target Text / Context:
        \(targetText)
        """
        
        await executeSession(with: prompt)
    }
    
    // MARK: - Helper Methods
    private func setGeneratingState(_ generating: Bool) async {
        await MainActor.run {
            self.isGenerating = generating
            if generating { self.errorMessage = nil }
        }
    }
    
    private func executeSession(with prompt: String) async {
        do {
            let response = try await session.respond(to: prompt)
            await MainActor.run {
                self.aiResponse = response.content.trimmingCharacters(in: .whitespacesAndNewlines)
                self.isGenerating = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = "Failed to process locally: \(error.localizedDescription)"
                self.isGenerating = false
            }
        }
    }
    
    // MARK: - Note AI features
    func generateNoteOutline(for topic: String) async {
        let targetText = topic.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !targetText.isEmpty else { return }
        
        await setGeneratingState(true)
        
        let prompt = """
            You are an expert note-taking assistant. Generate a structured, multi-header outline with clear markdown headers and bullet points for the following topic. Do not include conversational filler or pleasantries. Start directly with the outline.
            
            Topic: \(targetText)
            Outline:
            """
        
        await executeSession(with: prompt)
    }
    
    func generateSmartTemplate(for request: String) async {
        let targetText = request.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !targetText.isEmpty else { return }
        
        await setGeneratingState(true)
        
        let prompt = """
            You are a smart productivity assistant. Create a comprehensive, well-structured boilerplate template layout with sections, checkboxes, and placeholders based on the following request. Do not include conversational filler. Start directly with the template.
            
            Request: \(targetText)
            Template:
            """
        
        await executeSession(with: prompt)
    }
    
    func brainstormAndIdeate(for spark: String) async {
        let targetText = spark.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !targetText.isEmpty else { return }
        
        await setGeneratingState(true)
        
        let prompt = """
            You are a creative brainstorming partner. Generate a rich, categorized list of diverse ideas, perspectives, and key considerations based on the following creative spark. Do not include conversational filler. Start directly with the ideas.
            
            Creative Spark: \(targetText)
            Brainstorm Ideas:
            """
        
        await executeSession(with: prompt)
    }
    
    func summarizeDescription(_ description: String) async {
        let targetText = description.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !targetText.isEmpty else { return }
        
        await setGeneratingState(true)
        
        let prompt = """
        Summarize the following text concisely, highlighting the core takeaways and key points in a clean, structured overview or bulleted list. Do not include conversational filler or pleasantries.
        
        Original Text:
        \(targetText)
        
        Summary:
        """
        
        await executeSession(with: prompt)
    }
}
