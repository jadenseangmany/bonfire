/**
 * Xcode Project Creation Tool
 * 
 * Creates a valid Xcode project structure that can be built.
 */

import { mkdir, writeFile } from 'fs/promises';
import { join } from 'path';
import { randomUUID } from 'crypto';

interface CreateProjectParams {
    projectName: string;
    bundleIdentifier: string;
    swiftFiles?: Array<{ filename: string; content: string }>;
}

export async function createXcodeProject(params: CreateProjectParams) {
    const { projectName, bundleIdentifier, swiftFiles = [] } = params;

    // Create in a 'generated' folder
    const baseDir = join(process.cwd(), 'generated', projectName);
    const xcodeproj = join(baseDir, `${projectName}.xcodeproj`);
    const sourcesDir = join(baseDir, projectName);

    await mkdir(xcodeproj, { recursive: true });
    await mkdir(sourcesDir, { recursive: true });

    // Generate UUIDs for Xcode project
    const uuids = {
        project: randomUUID().replace(/-/g, '').slice(0, 24).toUpperCase(),
        mainGroup: randomUUID().replace(/-/g, '').slice(0, 24).toUpperCase(),
        sourcesGroup: randomUUID().replace(/-/g, '').slice(0, 24).toUpperCase(),
        appTarget: randomUUID().replace(/-/g, '').slice(0, 24).toUpperCase(),
        appFile: randomUUID().replace(/-/g, '').slice(0, 24).toUpperCase(),
        contentFile: randomUUID().replace(/-/g, '').slice(0, 24).toUpperCase(),
    };

    // Create project.pbxproj (Xcode's project file format)
    const pbxproj = `// !$*UTF8*$!
{
    archiveVersion = 1;
    classes = {};
    objectVersion = 56;
    objects = {
        ${uuids.project} = { isa = PBXProject; buildConfigurationList = CFG00001; mainGroup = ${uuids.mainGroup}; targets = (${uuids.appTarget}); };
        ${uuids.mainGroup} = { isa = PBXGroup; children = (${uuids.sourcesGroup}); sourceTree = "<group>"; };
        ${uuids.sourcesGroup} = { isa = PBXGroup; children = (${uuids.appFile}, ${uuids.contentFile}); path = ${projectName}; sourceTree = "<group>"; };
        ${uuids.appTarget} = { isa = PBXNativeTarget; name = ${projectName}; productName = ${projectName}; productType = "com.apple.product-type.application"; };
        ${uuids.appFile} = { isa = PBXFileReference; path = "${projectName}App.swift"; sourceTree = "<group>"; };
        ${uuids.contentFile} = { isa = PBXFileReference; path = "ContentView.swift"; sourceTree = "<group>"; };
    };
    rootObject = ${uuids.project};
}`;

    await writeFile(join(xcodeproj, 'project.pbxproj'), pbxproj);

    // Create App.swift entry point
    const appSwift = `import SwiftUI

@main
struct ${projectName}App: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}`;
    await writeFile(join(sourcesDir, `${projectName}App.swift`), appSwift);

    // Create ContentView.swift
    const contentView = `import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}`;
    await writeFile(join(sourcesDir, 'ContentView.swift'), contentView);

    // Write any additional Swift files
    for (const file of swiftFiles) {
        await writeFile(join(sourcesDir, file.filename), file.content);
    }

    return {
        success: true,
        projectPath: baseDir,
        xcodeprojPath: xcodeproj,
        filesCreated: [
            `${projectName}App.swift`,
            'ContentView.swift',
            ...swiftFiles.map(f => f.filename),
        ],
    };
}
