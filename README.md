# ClickUp MCP Server Installer for Claude Desktop

Easy installation scripts for integrating ClickUp with Claude Desktop using the Model Context Protocol (MCP) server.

## ⚠️ Important: Individual API Tokens Required

**Each user must use their own personal ClickUp API token.** This ensures:
- Proper access control and permissions
- Individual usage tracking
- Better security practices
- Compliance with ClickUp's API terms

## Prerequisites

- **Node.js** (v16 or higher) - [Download here](https://nodejs.org/)
- **Claude Desktop** application
- **Your Personal ClickUp API Token** - Get from ClickUp Settings > Apps

## Quick Installation

### Option 1: Automated Installation (Recommended)

1. Clone or download this repository:
```bash
git clone https://github.com/Fig1-ai/clickup-mcp-installer.git
cd clickup-mcp-installer
```

2. Run the installation script with YOUR personal API token:

```bash
# Mac/Linux
./install-clickup-mcp.sh YOUR_PERSONAL_CLICKUP_API_TOKEN

# Windows (Command Prompt)
install-clickup-mcp.bat YOUR_PERSONAL_CLICKUP_API_TOKEN

# Or run without token to be prompted
./install-clickup-mcp.sh
```

3. Restart Claude Desktop completely
4. Check Developer section in Claude Desktop - ClickUp should show as connected

### Option 2: Manual Installation

1. Install the package globally:
```bash
npm install -g @chykalophia/clickup-mcp-server
```

2. Find your Claude config directory:
   - **Mac**: `~/Library/Application Support/Claude/`
   - **Windows**: `%APPDATA%\Claude\`
   - **Linux**: `~/.config/Claude/`

3. Create/edit `claude_desktop_config.json`:
```json
{
  "mcpServers": {
    "clickup": {
      "command": "npx",
      "args": ["-y", "@chykalophia/clickup-mcp-server"],
      "env": {
        "CLICKUP_API_TOKEN": "YOUR_PERSONAL_API_TOKEN_HERE"
      }
    }
  }
}
```

4. Restart Claude Desktop

## Getting Your Personal ClickUp API Token

**Each user needs their own token:**

1. Log into ClickUp with your account
2. Click on your avatar (bottom left)
3. Go to **Settings**
4. Navigate to **Apps** section
5. Click **Generate** under "Personal API Token"
6. Copy the token (starts with `pk_`)
7. **Keep this token secure and don't share it**

## Available Commands in Claude Desktop

Once installed, you can use commands like:
- "List my tasks due this week"
- "Show my tasks in [space/folder/list name]"
- "Create a new task..."
- "Update task status..."
- "Show task details for..."
- "What are my high priority tasks?"

## Updating Your API Token

If you need to update your personal API token:

```bash
# Using the update script (created during installation)
~/.clickup-mcp-server/update-token.sh YOUR_NEW_PERSONAL_TOKEN

# Or manually edit the config file
# Mac: ~/Library/Application Support/Claude/claude_desktop_config.json
# Windows: %APPDATA%\Claude\claude_desktop_config.json
```

## Troubleshooting

### Server shows as "failed" in Claude Desktop

1. Verify YOUR API token is correct and active
2. Ensure Node.js is installed: `node --version`
3. Check that you're using your personal token, not someone else's
4. Check Claude Desktop logs in Developer section

### "Could not attach to MCP server" error

1. Verify the token format (should start with `pk_`)
2. Make sure the token is YOUR personal token
3. Completely quit and restart Claude Desktop
4. Check that the config file is valid JSON

### Commands not working or showing wrong data

1. Ensure you're using YOUR personal API token
2. Check you have appropriate permissions in ClickUp
3. Verify your API token has not expired
4. Make sure you have access to the workspaces you're querying

## Security Best Practices

- **Never share your personal API token** with others
- **Never commit API tokens** to version control
- **Each user must generate their own token**
- Store your token in a secure password manager
- Regularly rotate your API token
- Revoke tokens when leaving the organization

## For IT Administrators

To deploy across your organization:

1. Share this repository with your team
2. Instruct each user to:
   - Generate their own personal ClickUp API token
   - Run the installation script with their token
   - Keep their token secure

**Do NOT use a shared token** - this violates security best practices and ClickUp's terms of service.

## Support

- **ClickUp API Documentation**: https://clickup.com/api
- **Claude Desktop Support**: https://support.anthropic.com
- **MCP Protocol**: https://modelcontextprotocol.io
- **Issues**: [GitHub Issues](https://github.com/Fig1-ai/clickup-mcp-installer/issues)

## License

MIT License - See LICENSE file for details

The ClickUp MCP server is maintained by @chykalophia.