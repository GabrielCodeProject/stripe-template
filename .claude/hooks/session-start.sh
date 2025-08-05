#!/bin/bash

# NextJS Stripe Template - Session Start Hook
# Executes when Claude Code session starts

echo "🚀 Starting NextJS Stripe Template Development Session"
echo ""

# Load project structure into context
echo "📁 Project Structure:"
if [ -d "$CLAUDE_PROJECT_DIR/src" ]; then
    find "$CLAUDE_PROJECT_DIR/src" -type f \( -name "*.ts" -o -name "*.tsx" \) 2>/dev/null | head -20 || echo "  No TypeScript files found yet"
else
    echo "  src/ directory not found - new project?"
fi
echo ""

# Check environment variables
echo "🔧 Environment Check:"
[ -f "$CLAUDE_PROJECT_DIR/.env.local" ] && echo "  ✅ .env.local found" || echo "  ❌ .env.local missing"
[ -f "$CLAUDE_PROJECT_DIR/.env.example" ] && echo "  ✅ .env.example found" || echo "  ❌ .env.example missing - create from .env.local"
echo ""

# Check dependencies
echo "📦 Dependency Status:"
if [ -f "$CLAUDE_PROJECT_DIR/package.json" ]; then
    cd "$CLAUDE_PROJECT_DIR" && npm list --depth=0 2>/dev/null | grep -E "(next|stripe|prisma|zod)" || echo "  ⚠️  Some core dependencies may be missing"
else
    echo "  ❌ package.json not found"
fi
echo ""

# Check Docker status (PostgreSQL)
echo "🐳 Docker Status:"
docker ps 2>/dev/null | grep -q postgres && echo "  ✅ PostgreSQL container running" || echo "  ℹ️  PostgreSQL container not detected"
echo ""

# Validate required tools
echo "🛠️  Development Tools:"
node --version >/dev/null 2>&1 && echo "  ✅ Node.js $(node --version)" || echo "  ❌ Node.js not found"
npm --version >/dev/null 2>&1 && echo "  ✅ npm v$(npm --version)" || echo "  ❌ npm not found"

# Check for optional tools
if [ -f "$CLAUDE_PROJECT_DIR/package.json" ]; then
    cd "$CLAUDE_PROJECT_DIR"
    npx prisma --version >/dev/null 2>&1 && echo "  ✅ Prisma CLI installed" || echo "  ℹ️  Prisma CLI not installed yet"
    npx playwright --version >/dev/null 2>&1 && echo "  ✅ Playwright installed" || echo "  ℹ️  Playwright not installed yet"
fi

stripe --version >/dev/null 2>&1 && echo "  ✅ Stripe CLI v$(stripe --version 2>&1 | head -1)" || echo "  ℹ️  Stripe CLI not installed (optional)"

echo ""
echo "📌 Session initialized successfully!"
echo "   Run 'npm install' if dependencies are missing"
echo "   Check .env.local for required environment variables"