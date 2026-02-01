/**
 * MCP Tool Definitions
 * 
 * This file defines all the tools the AI can discover and call.
 * Each tool has:
 * - name: How the AI refers to it
 * - description: What the AI sees to understand the tool
 * - inputSchema: JSON Schema defining what parameters are expected
 */

import { z } from 'zod';
import { generateSwiftUIComponent } from './generate-swiftui.js';
import { createXcodeProject } from './create-project.js';
import { triggerBuild, getBuildStatus } from './build.js';
import { deployToTestFlight } from './testflight.js';
import { validateSwiftCode } from './validate.js';

// ============================================================
// TOOL DEFINITIONS
// These are what the AI sees when it asks "what tools do you have?"
// ============================================================

export const tools = [
    {
        name: 'generate_swiftui_component',
        description: 'Generate a SwiftUI view component from a natural language description. Returns Swift code.',
        inputSchema: {
            type: 'object',
            properties: {
                description: {
                    type: 'string',
                    description: 'Natural language description of the component',
                },
                componentName: {
                    type: 'string',
                    description: 'Name for the SwiftUI view (PascalCase)',
                },
                style: {
                    type: 'string',
                    enum: ['minimal', 'modern', 'playful', 'professional'],
                    description: 'Design style for the component',
                },
            },
            required: ['description', 'componentName'],
        },
    },
    {
        name: 'create_xcode_project',
        description: 'Create a complete Xcode project structure with generated Swift files.',
        inputSchema: {
            type: 'object',
            properties: {
                projectName: {
                    type: 'string',
                    description: 'Name of the Xcode project',
                },
                bundleIdentifier: {
                    type: 'string',
                    description: 'Bundle ID (e.g., com.example.myapp)',
                },
                swiftFiles: {
                    type: 'array',
                    items: {
                        type: 'object',
                        properties: {
                            filename: { type: 'string' },
                            content: { type: 'string' },
                        },
                    },
                    description: 'Swift files to include in the project',
                },
            },
            required: ['projectName', 'bundleIdentifier'],
        },
    },
    {
        name: 'trigger_build',
        description: 'Trigger a remote iOS build via GitHub Actions.',
        inputSchema: {
            type: 'object',
            properties: {
                projectPath: {
                    type: 'string',
                    description: 'Path to the Xcode project',
                },
                configuration: {
                    type: 'string',
                    enum: ['Debug', 'Release'],
                    description: 'Build configuration',
                },
            },
            required: ['projectPath'],
        },
    },
    {
        name: 'get_build_status',
        description: 'Check the status of a running build.',
        inputSchema: {
            type: 'object',
            properties: {
                buildId: {
                    type: 'string',
                    description: 'Build ID returned from trigger_build',
                },
            },
            required: ['buildId'],
        },
    },
    {
        name: 'deploy_testflight',
        description: 'Deploy a built IPA to TestFlight for beta testing.',
        inputSchema: {
            type: 'object',
            properties: {
                buildId: {
                    type: 'string',
                    description: 'Build ID of the completed build',
                },
                betaGroups: {
                    type: 'array',
                    items: { type: 'string' },
                    description: 'Beta tester groups to notify',
                },
            },
            required: ['buildId'],
        },
    },
    {
        name: 'validate_swift_code',
        description: 'Validate Swift code for syntax errors and SwiftUI best practices.',
        inputSchema: {
            type: 'object',
            properties: {
                code: {
                    type: 'string',
                    description: 'Swift code to validate',
                },
                filename: {
                    type: 'string',
                    description: 'Filename for context',
                },
            },
            required: ['code'],
        },
    },
];

// ============================================================
// TOOL EXECUTION
// This function routes tool calls to their implementations
// ============================================================

// Zod schemas for type-safe argument parsing
const GenerateSwiftUISchema = z.object({
    description: z.string(),
    componentName: z.string(),
    style: z.enum(['minimal', 'modern', 'playful', 'professional']).optional(),
});

const CreateProjectSchema = z.object({
    projectName: z.string(),
    bundleIdentifier: z.string(),
    swiftFiles: z.array(z.object({
        filename: z.string(),
        content: z.string(),
    })).optional(),
});

const TriggerBuildSchema = z.object({
    projectPath: z.string(),
    configuration: z.enum(['Debug', 'Release']).optional(),
});

const BuildStatusSchema = z.object({
    buildId: z.string(),
});

const DeploySchema = z.object({
    buildId: z.string(),
    betaGroups: z.array(z.string()).optional(),
});

const ValidateSchema = z.object({
    code: z.string(),
    filename: z.string().optional(),
});

/**
 * Execute a tool by name
 * 
 * This is called when the AI says "call generate_swiftui_component with {...}"
 */
export async function executeTool(name: string, args: Record<string, unknown>) {
    switch (name) {
        case 'generate_swiftui_component': {
            const parsed = GenerateSwiftUISchema.parse(args);
            return generateSwiftUIComponent(parsed);
        }
        case 'create_xcode_project': {
            const parsed = CreateProjectSchema.parse(args);
            return createXcodeProject(parsed);
        }
        case 'trigger_build': {
            const parsed = TriggerBuildSchema.parse(args);
            return triggerBuild(parsed);
        }
        case 'get_build_status': {
            const parsed = BuildStatusSchema.parse(args);
            return getBuildStatus(parsed.buildId);
        }
        case 'deploy_testflight': {
            const parsed = DeploySchema.parse(args);
            return deployToTestFlight(parsed);
        }
        case 'validate_swift_code': {
            const parsed = ValidateSchema.parse(args);
            return validateSwiftCode(parsed);
        }
        default:
            throw new Error(`Unknown tool: ${name}`);
    }
}
