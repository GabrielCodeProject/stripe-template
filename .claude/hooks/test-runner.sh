#!/bin/bash

# NextJS Stripe Template - Intelligent Test Runner
# Runs relevant tests based on changed files

cd "$CLAUDE_PROJECT_DIR" 2>/dev/null || exit 0

# Get the changed file from argument or environment
CHANGED_FILE="${1:-$FILE_PATH}"

if [ -z "$CHANGED_FILE" ]; then
    echo "ℹ️  No specific file to test"
    exit 0
fi

echo "🧪 Running tests for $(basename "$CHANGED_FILE")..."

# Determine test strategy based on file location
if [[ "$CHANGED_FILE" == */api/* ]]; then
    echo "  Running API tests..."
    npm test -- --testPathPattern="api" --passWithNoTests 2>/dev/null
    
elif [[ "$CHANGED_FILE" == */components/* ]]; then
    echo "  Running component tests..."
    npm test -- --testPathPattern="component" --passWithNoTests 2>/dev/null
    
elif [[ "$CHANGED_FILE" == */lib/* ]] || [[ "$CHANGED_FILE" == */utils/* ]]; then
    echo "  Running utility tests..."
    npm test -- --testPathPattern="lib\|util" --passWithNoTests 2>/dev/null
    
elif [[ "$CHANGED_FILE" == *stripe* ]] || [[ "$CHANGED_FILE" == *payment* ]]; then
    echo "  Running payment-related tests..."
    npm test -- --testPathPattern="stripe\|payment" --passWithNoTests 2>/dev/null
    
elif [[ "$CHANGED_FILE" == *.test.* ]] || [[ "$CHANGED_FILE" == *.spec.* ]]; then
    echo "  Running specific test file..."
    npm test -- "$CHANGED_FILE" 2>/dev/null
    
else
    # Try to find a corresponding test file
    BASE_NAME=$(basename "$CHANGED_FILE" | sed 's/\.[^.]*$//')
    DIR_NAME=$(dirname "$CHANGED_FILE")
    
    # Look for test files
    TEST_PATTERNS=(
        "${DIR_NAME}/${BASE_NAME}.test.ts"
        "${DIR_NAME}/${BASE_NAME}.test.tsx"
        "${DIR_NAME}/__tests__/${BASE_NAME}.test.ts"
        "${DIR_NAME}/__tests__/${BASE_NAME}.test.tsx"
    )
    
    for pattern in "${TEST_PATTERNS[@]}"; do
        if [ -f "$pattern" ]; then
            echo "  Found test: $pattern"
            npm test -- "$pattern" 2>/dev/null
            break
        fi
    done
fi

# Always run type checking
echo "  Running type check..."
npx tsc --noEmit --skipLibCheck 2>/dev/null && echo "  ✅ Type check passed" || echo "  ⚠️  Type issues detected"

exit 0