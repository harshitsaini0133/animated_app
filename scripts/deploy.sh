#!/bin/bash

# Production Deployment Script for Animated App
# This script automates the build and deployment process

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
APP_NAME="animated_app"
VERSION=$(grep 'version:' pubspec.yaml | awk '{print $2}' | cut -d'+' -f1)
BUILD_NUMBER=$(grep 'version:' pubspec.yaml | awk '{print $2}' | cut -d'+' -f2)
ENVIRONMENT=${1:-production}

echo -e "${BLUE}🚀 Starting deployment for $APP_NAME v$VERSION+$BUILD_NUMBER${NC}"
echo -e "${BLUE}Environment: $ENVIRONMENT${NC}"

# Function to print colored output
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    print_error "Flutter is not installed or not in PATH"
    exit 1
fi

# Check Flutter version
FLUTTER_VERSION=$(flutter --version | grep -o 'Flutter [0-9.]*' | cut -d' ' -f2)
print_status "Flutter version: $FLUTTER_VERSION"

# Clean previous builds
print_status "Cleaning previous builds..."
flutter clean

# Get dependencies
print_status "Getting dependencies..."
flutter pub get

# Run tests
print_status "Running tests..."
flutter test

# Generate code
print_status "Generating code..."
flutter packages pub run build_runner build --delete-conflicting-outputs

# Build for different platforms based on environment
case $ENVIRONMENT in
    "development")
        print_status "Building for development..."
        flutter build apk --debug
        flutter build ios --debug --no-codesign
        ;;
    "staging")
        print_status "Building for staging..."
        flutter build apk --release --flavor staging
        flutter build ios --release --flavor staging --no-codesign
        flutter build web --release
        ;;
    "production")
        print_status "Building for production..."
        
        # Android
        print_status "Building Android APK..."
        flutter build apk --release
        
        print_status "Building Android App Bundle..."
        flutter build appbundle --release
        
        # iOS
        print_status "Building iOS..."
        flutter build ios --release --no-codesign
        
        # Web
        print_status "Building Web..."
        flutter build web --release
        
        # Windows
        print_status "Building Windows..."
        flutter build windows --release
        
        # macOS
        print_status "Building macOS..."
        flutter build macos --release
        ;;
    *)
        print_error "Invalid environment: $ENVIRONMENT"
        print_warning "Valid environments: development, staging, production"
        exit 1
        ;;
esac

# Create deployment artifacts
print_status "Creating deployment artifacts..."
mkdir -p deploy

# Copy build artifacts
case $ENVIRONMENT in
    "production")
        cp build/app/outputs/flutter-apk/app-release.apk "deploy/${APP_NAME}-v${VERSION}-${BUILD_NUMBER}.apk"
        cp build/app/outputs/bundle/release/app-release.aab "deploy/${APP_NAME}-v${VERSION}-${BUILD_NUMBER}.aab"
        cp -r build/web "deploy/${APP_NAME}-v${VERSION}-${BUILD_NUMBER}-web"
        cp -r build/windows/runner/Release "deploy/${APP_NAME}-v${VERSION}-${BUILD_NUMBER}-windows"
        cp -r build/macos/Build/Products/Release "deploy/${APP_NAME}-v${VERSION}-${BUILD_NUMBER}-macos"
        ;;
    "staging")
        cp build/app/outputs/flutter-apk/app-staging-release.apk "deploy/${APP_NAME}-staging-v${VERSION}-${BUILD_NUMBER}.apk"
        cp -r build/web "deploy/${APP_NAME}-staging-v${VERSION}-${BUILD_NUMBER}-web"
        ;;
    "development")
        cp build/app/outputs/flutter-apk/app-debug.apk "deploy/${APP_NAME}-debug-v${VERSION}-${BUILD_NUMBER}.apk"
        ;;
esac

# Create deployment info
cat > "deploy/deployment-info.txt" << EOF
Deployment Information
=====================
App Name: $APP_NAME
Version: $VERSION
Build Number: $BUILD_NUMBER
Environment: $ENVIRONMENT
Build Date: $(date)
Flutter Version: $FLUTTER_VERSION
Git Commit: $(git rev-parse HEAD)
Git Branch: $(git branch --show-current)
EOF

# Optional: Upload to Firebase Hosting (for web)
if [ "$ENVIRONMENT" = "production" ] && command -v firebase &> /dev/null; then
    print_status "Deploying to Firebase Hosting..."
    firebase deploy --only hosting
fi

# Optional: Upload to Firebase App Distribution (for Android)
if [ "$ENVIRONMENT" = "staging" ] && command -v firebase &> /dev/null; then
    print_status "Uploading to Firebase App Distribution..."
    firebase appdistribution:distribute "deploy/${APP_NAME}-staging-v${VERSION}-${BUILD_NUMBER}.apk" \
        --app $(firebase apps:sdkconfig android | grep project_id | cut -d'"' -f4) \
        --groups "testers"
fi

print_status "Deployment completed successfully!"
print_status "Build artifacts are available in the 'deploy' directory"

# Show deployment summary
echo -e "${BLUE}📋 Deployment Summary:${NC}"
echo -e "${BLUE}=====================${NC}"
cat "deploy/deployment-info.txt"

echo -e "${GREEN}🎉 All done!${NC}" 