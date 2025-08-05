#!/bin/bash

# NextJS Stripe Template - Post-Code Quality Hook
# Executes after Edit/Write/MultiEdit operations

# Read the JSON input from Claude Code
INPUT=$(cat)

# Extract file path from the JSON input
FILE_PATH=$(echo "$INPUT" | grep -o '"file_path":"[^"]*' | cut -d'"' -f4)

# If no file path in input, try to extract from tool_input
if [ -z "$FILE_PATH" ]; then
    FILE_PATH=$(echo "$INPUT" | grep -o '"tool_input":{[^}]*"file_path":"[^"]*' | grep -o '"file_path":"[^"]*' | cut -d'"' -f4)
fi

# Skip if no file path found
if [ -z "$FILE_PATH" ]; then
    exit 0
fi

# Change to project directory
cd "$CLAUDE_PROJECT_DIR" 2>/dev/null || exit 0

# Only process TypeScript/JavaScript/React files
if [[ "$FILE_PATH" == *.ts ]] || [[ "$FILE_PATH" == *.tsx ]] || [[ "$FILE_PATH" == *.js ]] || [[ "$FILE_PATH" == *.jsx ]]; then
    
    echo "🎨 Running code quality checks on $(basename "$FILE_PATH")..."
    
    # Check if prettier is available and format
    if [ -f "package.json" ] && grep -q "prettier" package.json 2>/dev/null; then
        if [ -f ".prettierrc" ] || [ -f ".prettierrc.json" ] || [ -f "prettier.config.js" ]; then
            npx prettier --write "$FILE_PATH" 2>/dev/null && echo "  ✅ Code formatted with Prettier" || echo "  ⚠️  Prettier formatting skipped"
        else
            npx prettier --write "$FILE_PATH" --tab-width 2 --single-quote 2>/dev/null && echo "  ✅ Code formatted with Prettier (defaults)" || true
        fi
    fi
    
    # Check if ESLint is available and fix
    if [ -f "package.json" ] && grep -q "eslint" package.json 2>/dev/null; then
        if [ -f ".eslintrc.json" ] || [ -f ".eslintrc.js" ] || [ -f "eslint.config.js" ]; then
            npx eslint "$FILE_PATH" --fix 2>/dev/null && echo "  ✅ ESLint fixes applied" || echo "  ⚠️  ESLint check completed with warnings"
        fi
    fi
    
    # TypeScript type checking for .ts and .tsx files
    if [[ "$FILE_PATH" == *.ts ]] || [[ "$FILE_PATH" == *.tsx ]]; then
        if [ -f "tsconfig.json" ]; then
            npx tsc --noEmit --skipLibCheck "$FILE_PATH" 2>/dev/null && echo "  ✅ TypeScript check passed" || echo "  ⚠️  TypeScript check found issues"
        fi
    fi
    
    # Check for console.log statements
    if grep -q "console\.log" "$FILE_PATH" 2>/dev/null; then
        echo "  ⚠️  WARNING: console.log found - remove before production"
    fi
    
    # Check for TODO/FIXME comments
    if grep -q "TODO\|FIXME" "$FILE_PATH" 2>/dev/null; then
        echo "  📝 NOTE: TODO/FIXME comments found"
    fi
    
    # Check for proper error handling in API routes
    if [[ "$FILE_PATH" == */api/*/route.ts ]]; then
        if ! grep -q "try.*catch\|\.catch" "$FILE_PATH" 2>/dev/null; then
            echo "  ⚠️  Consider adding error handling to API route"
        fi
    fi
fi

# Prisma schema specific checks
if [[ "$FILE_PATH" == *schema.prisma ]]; then
    echo "🗄️  Validating Prisma schema..."
    
    # Validate schema
    npx prisma validate 2>/dev/null && echo "  ✅ Schema validation passed" || echo "  ❌ Schema validation failed"
    
    # Format schema
    npx prisma format 2>/dev/null && echo "  ✅ Schema formatted" || true
    
    # Generate Prisma client
    npx prisma generate 2>/dev/null && echo "  ✅ Prisma Client generated" || echo "  ⚠️  Failed to generate Prisma Client"
    
    # Check for Stripe-related fields
    if ! grep -q "stripeCustomerId" "$FILE_PATH" 2>/dev/null; then
        echo "  💡 TIP: Consider adding stripeCustomerId field for Stripe integration"
    fi
fi

exit 0