#!/bin/bash

# NextJS Stripe Template - Pre-File Validation Hook
# Executes before Read/Edit/Write/MultiEdit operations

# Read the JSON input from Claude Code
INPUT=$(cat)

# Extract file path from the JSON input (if available)
FILE_PATH=$(echo "$INPUT" | grep -o '"file_path":"[^"]*' | cut -d'"' -f4)

# If no file path in input, try to extract from tool_input
if [ -z "$FILE_PATH" ]; then
    FILE_PATH=$(echo "$INPUT" | grep -o '"tool_input":{[^}]*"file_path":"[^"]*' | grep -o '"file_path":"[^"]*' | cut -d'"' -f4)
fi

# Security validation for environment files
if [[ "$FILE_PATH" == *".env"* ]]; then
    echo "⚠️  WARNING: Accessing environment file"
    echo "   Ensure no secrets are exposed in code or commits"
fi

# API endpoint detection
if [[ "$FILE_PATH" == *"/api/"* ]] || [[ "$FILE_PATH" == *"route.ts"* ]]; then
    echo "🔒 API endpoint detected"
    echo "   Remember: Validate inputs, authenticate requests, handle errors"
fi

# Stripe-related file detection
if [[ "$FILE_PATH" == *"stripe"* ]] || [[ "$FILE_PATH" == *"payment"* ]] || [[ "$FILE_PATH" == *"checkout"* ]]; then
    echo "💳 Stripe-related file detected"
    echo "   Ensure: PCI compliance, webhook verification, proper error handling"
fi

# Prisma schema detection
if [[ "$FILE_PATH" == *"schema.prisma"* ]]; then
    echo "🗄️  Prisma schema file"
    echo "   Remember to run: npx prisma generate after changes"
fi

# Component file detection
if [[ "$FILE_PATH" == *"/components/"* ]] || [[ "$FILE_PATH" == *".tsx"* ]]; then
    # Check if it's likely a React component
    if [[ ! "$FILE_PATH" == *".test."* ]] && [[ ! "$FILE_PATH" == *".spec."* ]]; then
        echo "🎨 Component file detected"
        echo "   Best practices: TypeScript types, error boundaries, loading states"
    fi
fi

# Test file detection
if [[ "$FILE_PATH" == *".test."* ]] || [[ "$FILE_PATH" == *".spec."* ]]; then
    echo "🧪 Test file detected"
    echo "   Ensure comprehensive coverage and meaningful assertions"
fi

exit 0