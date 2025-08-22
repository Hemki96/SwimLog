import SwiftUI
import SwiftData

struct TemplatesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var sessionTemplates: [SessionTemplate]
    @Query private var setTemplates: [SetTemplate]
    
    @State private var showingNewSessionTemplate = false
    @State private var showingNewSetTemplate = false
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Tab Picker
                Picker("Template Type", selection: $selectedTab) {
                    Text("Session Templates").tag(0)
                    Text("Set Templates").tag(1)
                }
                .pickerStyle(.segmented)
                .padding()
                
                // Content
                TabView(selection: $selectedTab) {
                    SessionTemplatesList(
                        templates: sessionTemplates,
                        showingNewTemplate: $showingNewSessionTemplate
                    )
                    .tag(0)
                    
                    SetTemplatesList(
                        templates: setTemplates,
                        showingNewTemplate: $showingNewSetTemplate
                    )
                    .tag(1)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .navigationTitle("Templates")
            .sheet(isPresented: $showingNewSessionTemplate) {
                NewSessionTemplateView()
            }
            .sheet(isPresented: $showingNewSetTemplate) {
                NewSetTemplateView()
            }
        }
    }
}

struct SessionTemplatesList: View {
    let templates: [SessionTemplate]
    @Binding var showingNewTemplate: Bool
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        List {
            ForEach(templates) { template in
                NavigationLink(value: template) {
                    SessionTemplateRow(template: template)
                }
            }
            .onDelete(perform: deleteTemplates)
        }
        .navigationDestination(for: SessionTemplate.self) { template in
            SessionTemplateDetailView(template: template)
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingNewTemplate = true }) {
                    Image(systemName: "plus")
                }
            }
        }
    }
    
    private func deleteTemplates(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(templates[index])
            }
        }
    }
}

struct SetTemplatesList: View {
    let templates: [SetTemplate]
    @Binding var showingNewTemplate: Bool
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        List {
            ForEach(templates) { template in
                NavigationLink(value: template) {
                    SetTemplateRow(template: template)
                }
            }
            .onDelete(perform: deleteTemplates)
        }
        .navigationDestination(for: SetTemplate.self) { template in
            SetTemplateDetailView(template: template)
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingNewTemplate = true }) {
                    Image(systemName: "plus")
                }
            }
        }
    }
    
    private func deleteTemplates(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(templates[index])
            }
        }
    }
}

struct SessionTemplateRow: View {
    let template: SessionTemplate
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(template.name)
                    .font(.headline)
                
                Spacer()
                
                Text("\(template.sets.count) Sets")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if let description = template.templateDescription, !description.isEmpty {
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            HStack {
                if let category = template.category {
                    Text(category)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                }
                
                Spacer()
                
                Text("\(template.estimatedDuration) min")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

struct SetTemplateRow: View {
    let template: SetTemplate
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(template.name)
                    .font(.headline)
                
                Spacer()
                
                Text("\(template.repetitions)x")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if let description = template.setDescription, !description.isEmpty {
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            HStack {
                if let distance = template.distance {
                    Text("\(distance)m")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(8)
                }
                
                if let stroke = template.stroke {
                    Text(stroke)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(8)
                }
                
                Spacer()
                
                if let restInterval = template.restInterval {
                    Text("\(restInterval)s Pause")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    TemplatesView()
        .modelContainer(for: SessionTemplate.self, inMemory: true)
}
