# Blueprint Learning App

A comprehensive Flutter learning application designed to help students organize their coursework and track their academic progress.

## Features

### 🔐 Authentication
- **Login Page**: Simple login with demo credentials (username: 123, password: 123)
- **Sign Up Page**: User registration with form validation
- **Dummy Authentication**: No backend required for testing

### 🏠 Home Dashboard
- **Class List**: Grid view of all available classes with sample data
- **Class Cards**: Each card shows class title, description, instructor, and sample image
- **Modern UI**: Clean, modern design with proper spacing and shadows

### 📚 Class Detail Pages
Each class has 5 main navigation sections:

#### 📝 Summary Page
- Upload images, PDFs, and other files
- Camera integration for taking photos
- Gallery access for selecting images
- File management with delete functionality
- Empty state with helpful instructions

#### 📖 Notes Page
- Text note creation with rich text input
- File upload capabilities (images, PDFs, documents)
- Camera integration for quick photo notes
- Mixed content display (text + files)
- Note management and organization

#### 🧩 Quizzes Page
- Sample quiz data with different difficulty levels
- Progress tracking and completion status
- Quiz statistics and overview
- Start/Continue/Review quiz functionality
- Color-coded difficulty indicators

#### 🎥 Video Page
- Video lecture library with thumbnails
- Progress tracking for each video
- Play button overlays
- Duration and instructor information
- Watch status indicators

#### 📋 Homework Page
- Assignment tracking with due dates
- Priority levels (High, Medium, Low)
- Assignment types (Problem Set, Essay, Lab Report, etc.)
- Progress status (Not Started, In Progress, Submitted)
- Overdue and due soon indicators

## Project Structure

```
lib/
├── auth/
│   └── login_page.dart          # Login and Sign Up pages
├── screens/
│   ├── home_page.dart           # Main dashboard with class list
│   ├── class_detail_page.dart   # Class detail with 5 navigation tabs
│   ├── summary/
│   │   └── summary_page.dart    # Summary page with upload functionality
│   ├── notes/
│   │   └── notes_page.dart      # Notes page with text and file uploads
│   ├── quizzes/
│   │   └── quizzes_page.dart    # Quizzes and assessments
│   ├── video/
│   │   └── video_page.dart      # Video lectures and content
│   └── homework/
│       └── homework_page.dart   # Homework and assignments
└── main.dart                    # App entry point
```

## Dependencies

- `flutter`: SDK
- `cupertino_icons`: iOS-style icons
- `image_picker`: Camera and gallery access
- `file_picker`: File selection and upload

## Getting Started

1. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

2. **Run the App**:
   ```bash
   flutter run
   ```

3. **Login with Demo Credentials**:
   - Username: `123`
   - Password: `123`

## Key Features Implemented

### ✅ Authentication System
- Complete login/signup flow
- Form validation
- Demo credentials for testing
- Modern UI with proper error handling

### ✅ Class Management
- Sample class data with images
- Grid-based class selection
- Class detail navigation
- Instructor and description display

### ✅ File Upload System
- Image picker integration
- Camera functionality
- File picker for documents
- Upload progress and status
- File management and deletion

### ✅ Navigation System
- 5-tab navigation within each class
- Smooth transitions between pages
- Consistent UI/UX across all sections
- Proper state management

### ✅ Sample Data
- Realistic class information
- Sample quiz questions and progress
- Video lecture data with thumbnails
- Assignment tracking with deadlines
- Progress indicators and statistics

## UI/UX Design

- **Material Design 3**: Modern, clean interface
- **Consistent Color Scheme**: Blue primary color with proper contrast
- **Responsive Layout**: Works on different screen sizes
- **Intuitive Navigation**: Easy-to-use tab system
- **Visual Feedback**: Loading states, success/error messages
- **Empty States**: Helpful guidance when no content is available

## Future Enhancements

- Backend integration for real data
- User authentication with real accounts
- File storage and cloud sync
- Real video player integration
- Quiz taking functionality
- Assignment submission system
- Progress analytics and reporting
- Push notifications for deadlines
- Offline mode support

## Demo Data

The app includes comprehensive sample data:
- 6 different classes with realistic information
- 4 quizzes with varying difficulty levels
- 5 video lectures with progress tracking
- 5 assignments with different types and deadlines
- Sample images from Unsplash for visual appeal

## Technical Implementation

- **State Management**: StatefulWidget for local state
- **Navigation**: MaterialPageRoute for page transitions
- **File Handling**: image_picker and file_picker packages
- **UI Components**: Custom widgets for reusability
- **Error Handling**: Try-catch blocks with user feedback
- **Form Validation**: Input validation with error messages

This Blueprint Learning App provides a solid foundation for a comprehensive educational platform with room for future expansion and backend integration.