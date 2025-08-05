#!/bin/bash

# NextJS Stripe Template - Stop Quality Gate Hook
# Executes when Claude Code finishes responding

echo "🏁 Running comprehensive quality checks..."
echo ""

# Change to project directory
cd "$CLAUDE_PROJECT_DIR" 2>/dev/null || exit 0

# Check if package.json exists
if [ ! -f "package.json" ]; then
    echo "⚠️  No package.json found - skipping quality checks"
    exit 0
fi

# Build validation
echo "🔨 Build validation..."
if grep -q '"build"' package.json 2>/dev/null; then
    # Try to run build with timeout
    timeout 60 npm run build > /tmp/build.log 2>&1
    BUILD_EXIT_CODE=$?
    
    if [ $BUILD_EXIT_CODE -eq 0 ]; then
        echo "  ✅ Build successful"
        rm -f /tmp/build.log
    elif [ $BUILD_EXIT_CODE -eq 124 ]; then
        echo "  ⚠️  Build timed out after 60 seconds"
        [ -f /tmp/build.log ] && tail -20 /tmp/build.log
    else
        echo "  ❌ Build failed (exit code: $BUILD_EXIT_CODE)"
        [ -f /tmp/build.log ] && tail -20 /tmp/build.log
    fi
else
    echo "  ℹ️  No build script found"
fi
echo ""

# Type checking
echo "📝 Type checking..."
if [ -f "tsconfig.json" ]; then
    npx tsc --noEmit --skipLibCheck 2>&1 | head -10
    if [ ${PIPESTATUS[0]} -eq 0 ]; then
        echo "  ✅ TypeScript check passed"
    else
        echo "  ⚠️  TypeScript issues detected"
    fi
else
    echo "  ℹ️  No TypeScript configuration found"
fi
echo ""

# Test suite (with timeout)
echo "🧪 Running tests..."
if grep -q '"test"' package.json 2>/dev/null; then
    timeout 30 npm test -- --passWithNoTests 2>&1 | head -20
    TEST_EXIT_CODE=${PIPESTATUS[0]}
    
    if [ $TEST_EXIT_CODE -eq 0 ]; then
        echo "  ✅ Tests passed"
    elif [ $TEST_EXIT_CODE -eq 124 ]; then
        echo "  ⚠️  Tests timed out after 30 seconds"
    else
        echo "  ⚠️  Some tests may have failed"
    fi
else
    echo "  ℹ️  No test script found"
fi
echo ""

# Security checks
echo "🔒 Security validation..."

# Check for exposed secrets in src directory
if [ -d "src" ]; then
    SECRET_COUNT=$(grep -r "sk_live\|sk_test_[A-Za-z0-9]\{24,\}" src/ 2>/dev/null | wc -l)
    if [ $SECRET_COUNT -gt 0 ]; then
        echo "  ❌ CRITICAL: Potential API keys exposed in source code!"
    else
        echo "  ✅ No exposed Stripe keys found"
    fi
fi

# Check for console.log in production code
if [ -d "src" ]; then
    CONSOLE_COUNT=$(grep -r "console\.log" src/ --include="*.ts" --include="*.tsx" 2>/dev/null | grep -v ".test." | grep -v ".spec." | wc -l)
    if [ $CONSOLE_COUNT -gt 0 ]; then
        echo "  ⚠️  Found $CONSOLE_COUNT console.log statements (remove before production)"
    else
        echo "  ✅ No console.log statements in production code"
    fi
fi
echo ""

# Environment setup check
echo "🔧 Environment setup..."
[ -f ".env.local" ] && echo "  ✅ .env.local exists" || echo "  ⚠️  .env.local missing"
[ -f ".env.example" ] && echo "  ✅ .env.example exists" || echo "  ⚠️  .env.example missing"

# Check for required environment variables in .env.example
if [ -f ".env.example" ]; then
    REQUIRED_VARS=("DATABASE_URL" "STRIPE_SECRET_KEY" "STRIPE_PUBLISHABLE_KEY" "STRIPE_WEBHOOK_SECRET")
    MISSING_VARS=()
    
    for var in "${REQUIRED_VARS[@]}"; do
        if ! grep -q "^$var=" .env.example 2>/dev/null; then
            MISSING_VARS+=("$var")
        fi
    done
    
    if [ ${#MISSING_VARS[@]} -gt 0 ]; then
        echo "  ⚠️  Missing in .env.example: ${MISSING_VARS[*]}"
    fi
fi
echo ""

# Docker setup check
echo "🐳 Deployment readiness..."
[ -f "Dockerfile" ] && echo "  ✅ Dockerfile exists" || echo "  ℹ️  No Dockerfile (add for containerized deployment)"
[ -f "docker-compose.yml" ] && echo "  ✅ docker-compose.yml exists" || echo "  ℹ️  No docker-compose.yml"
[ -f ".dockerignore" ] && echo "  ✅ .dockerignore exists" || echo "  ℹ️  No .dockerignore"
echo ""

# Error pages check
echo "📄 Error handling..."
[ -f "src/app/error.tsx" ] || [ -f "app/error.tsx" ] && echo "  ✅ Global error boundary exists" || echo "  ⚠️  Add error.tsx for error handling"
[ -f "src/app/not-found.tsx" ] || [ -f "app/not-found.tsx" ] && echo "  ✅ 404 page exists" || echo "  ⚠️  Add not-found.tsx for 404 handling"
echo ""

# Performance check - check for large dependencies
echo "⚡ Performance check..."
if [ -f "package.json" ]; then
    LARGE_DEPS=$(grep -E '"(moment|lodash)"' package.json 2>/dev/null | wc -l)
    if [ $LARGE_DEPS -gt 0 ]; then
        echo "  ⚠️  Large dependencies detected (consider lighter alternatives)"
    else
        echo "  ✅ No known large dependencies"
    fi
fi

# Git status summary
if [ -d ".git" ]; then
    echo ""
    echo "📊 Git status:"
    MODIFIED_COUNT=$(git status --porcelain 2>/dev/null | wc -l)
    if [ $MODIFIED_COUNT -gt 0 ]; then
        echo "  📝 $MODIFIED_COUNT file(s) modified"
        echo "  Use 'git add' and 'git commit' when ready"
    else
        echo "  ✅ Working directory clean"
    fi
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✨ Quality checks completed!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

exit 0