/**
 * SwiftUI Code Generation Tool
 * 
 * This tool calls Claude to generate SwiftUI code from a description.
 */

import Anthropic from '@anthropic-ai/sdk';

interface GenerateParams {
    description: string;
    componentName: string;
    style?: 'minimal' | 'modern' | 'playful' | 'professional';
}

// Style-specific prompts to guide Claude's code generation
const STYLE_PROMPTS: Record<string, string> = {
    minimal: 'Use minimal design: lots of whitespace, subtle gray colors, clean lines, no gradients.',
    modern: 'Use modern design: gradients, blur effects, rounded corners (16-20pt), bold SF Pro typography.',
    playful: 'Use playful design: bright colors, rounded shapes, subtle bounce animations.',
    professional: 'Use professional design: neutral colors, clean lines, formal typography.',
};

export async function generateSwiftUIComponent(params: GenerateParams) {
    const { description, componentName, style = 'modern' } = params;

    const anthropic = new Anthropic();

    const styleGuide = STYLE_PROMPTS[style];

    const message = await anthropic.messages.create({
        model: 'claude-sonnet-4-20250514',
        max_tokens: 4096,
        system: `You are an expert SwiftUI developer. Generate production-ready Swift code.
        
Guidelines:
- Use iOS 17+ SwiftUI features
- Use @State private var for local state
- Include proper SF Symbols
- Support dark mode with semantic colors
- Add #Preview macro
- ${styleGuide}

Return ONLY the Swift code, no explanations.`,
        messages: [
            {
                role: 'user',
                content: `Create a SwiftUI view called "${componentName}" that: ${description}`,
            },
        ],
    });

    // Extract code from response
    const textContent = message.content.find(c => c.type === 'text');
    const code = textContent?.text || '';

    // Clean up markdown code blocks if present
    const cleanCode = code
        .replace(/```swift\n?/g, '')
        .replace(/```\n?/g, '')
        .trim();

    return {
        success: true,
        componentName,
        code: cleanCode,
        style,
    };
}
