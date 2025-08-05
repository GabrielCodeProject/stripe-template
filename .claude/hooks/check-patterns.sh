#!/bin/bash

# NextJS Stripe Template - Pattern Checking Helper
# Can be called manually or from other hooks

cd "$CLAUDE_PROJECT_DIR" 2>/dev/null || exit 0

echo "🔍 Pattern validation..."

# Check for proper component structure
if [ -d "src/components" ] || [ -d "components" ]; then
    echo "  Checking component exports..."
    find . -path "*/components/*.tsx" -type f 2>/dev/null | while read -r file; do
        if [[ ! "$file" == *.test.* ]] && [[ ! "$file" == *.spec.* ]]; then
            if ! grep -q "export.*function\|export.*const.*=.*>\|export default" "$file" 2>/dev/null; then
                echo "    ⚠️  $(basename "$file"): Missing proper component export"
            fi
        fi
    done
fi

# Check for proper API route structure
if [ -d "src/app/api" ] || [ -d "app/api" ]; then
    echo "  Checking API routes..."
    find . -path "*/api/*/route.ts" -type f 2>/dev/null | while read -r file; do
        if ! grep -q "export.*async.*function.*GET\|POST\|PUT\|DELETE\|PATCH" "$file" 2>/dev/null; then
            echo "    ⚠️  $(basename "$(dirname "$file")")/route.ts: Missing async export functions"
        fi
    done
fi

# Check for error boundaries
ERROR_BOUNDARIES=$(find . -name "error.tsx" -type f 2>/dev/null | wc -l)
if [ $ERROR_BOUNDARIES -eq 0 ]; then
    echo "  ⚠️  No error boundaries found (error.tsx files)"
fi

# Check for loading states
LOADING_FILES=$(find . -name "loading.tsx" -type f 2>/dev/null | wc -l)
if [ $LOADING_FILES -eq 0 ]; then
    echo "  💡 Consider adding loading.tsx files for better UX"
fi

exit 0