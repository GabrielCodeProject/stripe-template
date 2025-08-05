#!/bin/bash

# NextJS Stripe Template - Security Scanner
# Performs comprehensive security checks

cd "$CLAUDE_PROJECT_DIR" 2>/dev/null || exit 0

echo "🔒 Security scan in progress..."

FOUND_ISSUES=0

# Check for exposed secrets
echo "  Scanning for exposed secrets..."
if [ -d "src" ]; then
    # Stripe keys
    if grep -r "sk_live_" src/ 2>/dev/null; then
        echo "    🚨 CRITICAL: Live Stripe secret key exposed!"
        FOUND_ISSUES=$((FOUND_ISSUES + 1))
    fi
    
    if grep -r "sk_test_[A-Za-z0-9]\{24,\}" src/ 2>/dev/null | grep -v ".env"; then
        echo "    ⚠️  Test Stripe key found in source (move to .env)"
        FOUND_ISSUES=$((FOUND_ISSUES + 1))
    fi
    
    # Database URLs
    if grep -r "postgresql://\|mysql://\|mongodb://" src/ 2>/dev/null | grep -v ".env" | grep -v ".example"; then
        echo "    ⚠️  Database URL found in source (move to .env)"
        FOUND_ISSUES=$((FOUND_ISSUES + 1))
    fi
    
    # JWT secrets
    if grep -r "JWT_SECRET\|NEXTAUTH_SECRET" src/ 2>/dev/null | grep -v "process.env"; then
        echo "    ⚠️  Authentication secret possibly hardcoded"
        FOUND_ISSUES=$((FOUND_ISSUES + 1))
    fi
fi

# Check for SQL injection risks
echo "  Checking for SQL injection risks..."
if grep -r "query.*\${.*}\|execute.*\${.*}" src/ --include="*.ts" --include="*.tsx" 2>/dev/null; then
    echo "    ⚠️  Potential SQL injection risk (use parameterized queries)"
    FOUND_ISSUES=$((FOUND_ISSUES + 1))
fi

# Check for XSS risks
echo "  Checking for XSS vulnerabilities..."
if grep -r "dangerouslySetInnerHTML" src/ --include="*.tsx" 2>/dev/null; then
    echo "    ⚠️  dangerouslySetInnerHTML usage detected (ensure content is sanitized)"
fi

# Check for unvalidated inputs in API routes
echo "  Checking API input validation..."
if [ -d "src/app/api" ] || [ -d "app/api" ]; then
    find . -path "*/api/*/route.ts" -type f 2>/dev/null | while read -r file; do
        if grep -q "req.body\|request.json()" "$file" 2>/dev/null; then
            if ! grep -q "parse\|validate\|schema" "$file" 2>/dev/null; then
                echo "    ⚠️  $(basename "$(dirname "$file")"): Unvalidated request body"
                FOUND_ISSUES=$((FOUND_ISSUES + 1))
            fi
        fi
    done
fi

# Check for proper authentication
echo "  Checking authentication..."
API_ROUTES=$(find . -path "*/api/*/route.ts" -type f 2>/dev/null | wc -l)
if [ $API_ROUTES -gt 0 ]; then
    AUTH_ROUTES=$(find . -path "*/api/*/route.ts" -type f -exec grep -l "auth\|session\|token\|getServerSession" {} \; 2>/dev/null | wc -l)
    if [ $AUTH_ROUTES -eq 0 ]; then
        echo "    ⚠️  No authentication found in API routes"
    fi
fi

# Check .env.example for completeness
if [ -f ".env.example" ]; then
    echo "  Checking environment configuration..."
    REQUIRED_VARS=("DATABASE_URL" "STRIPE_SECRET_KEY" "STRIPE_PUBLISHABLE_KEY" "STRIPE_WEBHOOK_SECRET" "NEXTAUTH_SECRET" "NEXTAUTH_URL")
    for var in "${REQUIRED_VARS[@]}"; do
        if ! grep -q "^$var=" .env.example 2>/dev/null; then
            echo "    ℹ️  $var not documented in .env.example"
        fi
    done
fi

# Summary
echo ""
if [ $FOUND_ISSUES -eq 0 ]; then
    echo "✅ Security scan completed - No critical issues found"
else
    echo "⚠️  Security scan found $FOUND_ISSUES issue(s) requiring attention"
fi

exit 0