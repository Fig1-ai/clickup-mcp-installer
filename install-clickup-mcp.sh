#!/bin/bash

# ClickUp MCP Server Installation Script for Organizations
# This script sets up the ClickUp MCP server for Claude Desktop

set -e

echo "================================================"
echo "ClickUp MCP Server Installation for Claude Desktop"
echo "================================================"
echo ""

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo "❌ Node.js is not installed. Please install Node.js first."
    echo "   Visit: https://nodejs.org/"
    exit 1
fi

echo "✅ Node.js is installed (version: $(node --version))"

# Detect operating system
OS_TYPE="unknown"
CONFIG_DIR=""

if [[ "$OSTYPE" == "darwin"* ]]; then
    OS_TYPE="macos"
    CONFIG_DIR="$HOME/Library/Application Support/Claude"
elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "win32" ]]; then
    OS_TYPE="windows"
    CONFIG_DIR="$APPDATA/Claude"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS_TYPE="linux"
    CONFIG_DIR="$HOME/.config/Claude"
else
    echo "⚠️  Unsupported operating system: $OSTYPE"
    echo "    Attempting to use default Linux path..."
    CONFIG_DIR="$HOME/.config/Claude"
fi

echo "📍 Detected OS: $OS_TYPE"
echo "📁 Claude config directory: $CONFIG_DIR"
echo ""

# Create installation directory in user's home
INSTALL_DIR="$HOME/.clickup-mcp-server"
echo "📦 Installing ClickUp MCP server to: $INSTALL_DIR"

# Create directory if it doesn't exist
mkdir -p "$INSTALL_DIR"
cd "$INSTALL_DIR"

# Initialize npm project if package.json doesn't exist
if [ ! -f "package.json" ]; then
    npm init -y > /dev/null 2>&1
fi

# Install the ClickUp MCP server
echo "⏳ Installing @chykalophia/clickup-mcp-server..."
npm install @chykalophia/clickup-mcp-server@latest

echo "✅ ClickUp MCP server installed successfully"
echo ""

# Check for API token
if [ -z "$1" ]; then
    echo "================================================"
    echo "⚠️  IMPORTANT: Personal ClickUp API Token Required"
    echo "================================================"
    echo ""
    echo "Each user must use their OWN personal ClickUp API token."
    echo ""
    echo "To get YOUR personal token:"
    echo "1. Log into ClickUp with YOUR account"
    echo "2. Go to Settings > Apps"
    echo "3. Generate a Personal API Token"
    echo "4. Copy the token (starts with 'pk_')"
    echo ""
    read -p "Enter YOUR personal ClickUp API token: " API_TOKEN
else
    API_TOKEN="$1"
fi

# Validate API token format (basic check)
if [[ ! "$API_TOKEN" =~ ^pk_[0-9]+_[A-Z0-9]{32}$ ]]; then
    echo "⚠️  Warning: API token format looks unusual. ClickUp tokens usually start with 'pk_'"
    read -p "Continue anyway? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Create Claude config directory if it doesn't exist
mkdir -p "$CONFIG_DIR"

# Get the actual path to the installed server
SERVER_PATH="$INSTALL_DIR/node_modules/@chykalophia/clickup-mcp-server/build/index.js"

# Create or update the Claude Desktop config
CONFIG_FILE="$CONFIG_DIR/claude_desktop_config.json"

# Check if config file exists and has content
if [ -f "$CONFIG_FILE" ] && [ -s "$CONFIG_FILE" ]; then
    echo "📝 Existing configuration found. Backing up to $CONFIG_FILE.backup"
    cp "$CONFIG_FILE" "$CONFIG_FILE.backup"
    
    # Use node to merge configurations
    node -e "
    const fs = require('fs');
    const existingConfig = JSON.parse(fs.readFileSync('$CONFIG_FILE', 'utf8'));
    
    if (!existingConfig.mcpServers) {
        existingConfig.mcpServers = {};
    }
    
    existingConfig.mcpServers.clickup = {
        command: 'node',
        args: ['$SERVER_PATH'],
        env: {
            CLICKUP_API_TOKEN: '$API_TOKEN'
        }
    };
    
    fs.writeFileSync('$CONFIG_FILE', JSON.stringify(existingConfig, null, 2));
    console.log('✅ Configuration updated successfully');
    "
else
    # Create new configuration
    cat > "$CONFIG_FILE" << EOF
{
  "mcpServers": {
    "clickup": {
      "command": "node",
      "args": ["$SERVER_PATH"],
      "env": {
        "CLICKUP_API_TOKEN": "$API_TOKEN"
      }
    }
  }
}
EOF
    echo "✅ Configuration created successfully"
fi

# Create an update script for easy token updates
UPDATE_SCRIPT="$INSTALL_DIR/update-token.sh"
cat > "$UPDATE_SCRIPT" << 'EOF'
#!/bin/bash

CONFIG_FILE_LOCATIONS=(
    "$HOME/Library/Application Support/Claude/claude_desktop_config.json"
    "$APPDATA/Claude/claude_desktop_config.json"
    "$HOME/.config/Claude/claude_desktop_config.json"
)

CONFIG_FILE=""
for location in "${CONFIG_FILE_LOCATIONS[@]}"; do
    if [ -f "$location" ]; then
        CONFIG_FILE="$location"
        break
    fi
done

if [ -z "$CONFIG_FILE" ]; then
    echo "❌ Could not find Claude Desktop configuration file"
    exit 1
fi

if [ -z "$1" ]; then
    echo "Usage: ./update-token.sh YOUR_NEW_API_TOKEN"
    exit 1
fi

NEW_TOKEN="$1"

# Update the token using node
node -e "
const fs = require('fs');
const config = JSON.parse(fs.readFileSync('$CONFIG_FILE', 'utf8'));
if (config.mcpServers && config.mcpServers.clickup) {
    config.mcpServers.clickup.env.CLICKUP_API_TOKEN = '$NEW_TOKEN';
    fs.writeFileSync('$CONFIG_FILE', JSON.stringify(config, null, 2));
    console.log('✅ API token updated successfully');
} else {
    console.error('❌ ClickUp server configuration not found');
    process.exit(1);
}
"
EOF

chmod +x "$UPDATE_SCRIPT"

# Test the installation
echo ""
echo "🧪 Testing the installation..."
if timeout 2 node "$SERVER_PATH" 2>&1 | grep -q "ClickUp MCP server running" || [ $? -eq 124 ]; then
    echo "✅ Server test successful!"
else
    echo "⚠️  Server test may have issues. Please check the configuration."
fi

echo ""
echo "================================================"
echo "🎉 Installation Complete!"
echo "================================================"
echo ""
echo "Next steps:"
echo "1. Completely quit Claude Desktop (Cmd+Q on Mac, Alt+F4 on Windows)"
echo "2. Reopen Claude Desktop"
echo "3. Check the Developer section - ClickUp should appear as connected"
echo ""
echo "📝 Your configuration has been saved to:"
echo "   $CONFIG_FILE"
echo ""
echo "🔑 To update your API token later, run:"
echo "   $INSTALL_DIR/update-token.sh YOUR_NEW_TOKEN"
echo ""
echo "📦 ClickUp MCP server installed at:"
echo "   $INSTALL_DIR"
echo ""
echo "Need help? Check the server logs in Claude Desktop's Developer section."