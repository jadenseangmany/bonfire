/**
 * Swift Code Validation Tool
 * 
 * Validates Swift code for syntax errors and SwiftUI best practices.
 */

interface ValidateParams {
    code: string;
    filename?: string;
}

export interface ValidationIssue {
    line: number;
    severity: 'error' | 'warning' | 'suggestion';
    message: string;
}

export async function validateSwiftCode(params: ValidateParams) {
    const { code, filename = 'Component.swift' } = params;
    const issues: ValidationIssue[] = [];
    const lines = code.split('\n');

    // Check bracket balance
    let braceCount = 0;
    let parenCount = 0;

    for (const [index, line] of lines.entries()) {
        const lineNum = index + 1;

        braceCount += (line.match(/{/g) || []).length;
        braceCount -= (line.match(/}/g) || []).length;
        parenCount += (line.match(/\(/g) || []).length;
        parenCount -= (line.match(/\)/g) || []).length;

        // Check for @State without private
        if (line.includes('@State') && !line.includes('private') && line.includes('var')) {
            issues.push({
                line: lineNum,
                severity: 'warning',
                message: '@State properties should be private',
            });
        }
    }

    // Check for unmatched brackets
    if (braceCount !== 0) {
        issues.push({
            line: lines.length,
            severity: 'error',
            message: `Unmatched curly braces: ${braceCount > 0 ? 'missing }' : 'extra }'}`,
        });
    }

    if (parenCount !== 0) {
        issues.push({
            line: lines.length,
            severity: 'error',
            message: `Unmatched parentheses: ${parenCount > 0 ? 'missing )' : 'extra )'}`,
        });
    }

    // Check for View conformance
    if (!code.includes(': View')) {
        issues.push({
            line: 1,
            severity: 'error',
            message: 'SwiftUI views must conform to the View protocol',
        });
    }

    // Check for body property
    if (!code.includes('var body')) {
        issues.push({
            line: 1,
            severity: 'error',
            message: 'SwiftUI views must have a body property',
        });
    }

    const hasErrors = issues.some(i => i.severity === 'error');

    return {
        valid: !hasErrors,
        filename,
        issues,
        suggestions: !code.includes('#Preview')
            ? ['Add #Preview for live Xcode previews']
            : [],
    };
}
