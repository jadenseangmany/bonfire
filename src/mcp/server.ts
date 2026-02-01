/**
 * Bonfire MCP Server
 * 
 * This is the Model Context Protocol server that exposes tools
 * for the AI to discover and call.
 */

import { Server } from '@modelcontextprotocol/sdk/server/index.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import {
    CallToolRequestSchema,
    ListToolsRequestSchema,
    Tool,
} from '@modelcontextprotocol/sdk/types.js';
import { tools, executeTool } from './tools/index.js';

/**
 * The MCP Server class
 * 
 * HOW IT WORKS:
 * 1. AI connects to this server via stdio (standard input/output)
 * 2. AI asks "what tools do you have?" → we return our tool list
 * 3. AI calls a tool with arguments → we execute and return result
 */
export class BonfireMCPServer {
    private server: Server;

    constructor() {
        // Create MCP server instance
        this.server = new Server(
            {
                name: 'bonfire-mcp',
                version: '0.1.0',
            },
            {
                capabilities: {
                    tools: {},  // We support tools
                },
            }
        );

        this.setupHandlers();
    }

    /**
     * Set up the request handlers
     * 
     * The MCP protocol has specific message types:
     * - tools/list → Return all available tools
     * - tools/call → Execute a specific tool
     */
    private setupHandlers() {
        // When AI asks "what tools do you have?"
        this.server.setRequestHandler(ListToolsRequestSchema, async () => {
            // Return our 6 tools with their schemas
            return {
                tools: tools as unknown as Tool[],
            };
        });

        // When AI says "call this tool with these arguments"
        this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
            const { name, arguments: args } = request.params;

            try {
                // Execute the tool and return result
                const result = await executeTool(name, args ?? {});
                return {
                    content: [
                        {
                            type: 'text',
                            text: JSON.stringify(result, null, 2),
                        },
                    ],
                };
            } catch (error) {
                // Return error if something goes wrong
                const message = error instanceof Error ? error.message : 'Unknown error';
                return {
                    content: [
                        {
                            type: 'text',
                            text: `Error: ${message}`,
                        },
                    ],
                    isError: true,
                };
            }
        });
    }

    /**
     * Start the server
     * 
     * Uses stdio transport - the AI talks to us via stdin/stdout
     * (This is how Claude Desktop and other MCP clients communicate)
     */
    async run() {
        const transport = new StdioServerTransport();
        await this.server.connect(transport);
        console.error('🔥 Bonfire MCP Server running on stdio');
    }
}

// Start the server when this file is run directly
const server = new BonfireMCPServer();
server.run().catch(console.error);
