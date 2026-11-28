#!/bin/bash
# Create a new Flutter project structure and copy existing code
echo "Creating new Flutter project structure..."

# Create Flutter project
flutter create arabic_letters_new --org com.arabic.letters.tracing --platform android

# Copy existing code to new project
cp -r arabic_letters_app/lib/* new_project/lib/
cp -r arabic_letters_app/assets/* new_project/assets/
cp -r arabic_letters_app/pubspec.yaml new_project/

# Replace pubspec.yaml with our working version
cp arabic_letters_app/pubspec.yaml new_project/

# Copy Android code
cp -r arabic_letters_app/android/* new_project/android/
cp -r arabic_letters_app/android/app/* new_project/android/app/

# Update pubspec.yaml to reference new project
sed -i '' "s/name: arabic_letters_app/name: arabic_letters_new/g" new_project/pubspec.yaml

echo "Project structure created. Copying existing code..."
echo "To build the APK, run: cd new_project && flutter build apk --release"