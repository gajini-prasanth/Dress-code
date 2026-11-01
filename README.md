# DressGuard AI: AI-Powered Student Dress Code Detection & Monitoring System

DressGuard AI is a full-stack, enterprise-grade demonstration system featuring:
1. **Flutter Mobile Application** (`dressguard-mobile`) with Material Design 3.
2. **Spring Boot 3.x REST API Backend** (`dressguard-backend`) with Java 21, JPA/Hibernate, and JWT authentication.
3. **Python FastAPI AI Microservice** (`dressguard-ai`) with YOLOv11 & OpenCV inference.
4. **MySQL 8 Database** (`database/schema.sql`) with pre-seeded demonstration accounts and students.

---

## 1. Architecture Overview

```mermaid
graph TD
    User([Staff / Mobile User]) <-->|REST / Multipart JWT| FlutterApp[Flutter Mobile App : Material 3]
    FlutterApp <-->|Port 8080| SpringBoot[Spring Boot 3 Backend]
    SpringBoot <-->|Port 3306| MySQL[(MySQL 8 Database)]
    SpringBoot <-->|Port 8000 REST| FastAPI[Python FastAPI Microservice]
    FastAPI <-->|Inference| YOLO[YOLOv11 Object Detection]
```

---

## 2. Quick Start & Execution Guide

### Step 1: Start MySQL Database
1. Launch **XAMPP Control Panel** (`C:\xampp\xampp-control.exe`).
2. Click **Start** next to MySQL (port `3306`).
3. Import the database schema and sample records:
   - Open phpMyAdmin (`http://localhost/phpmyadmin`) or MySQL CLI.
   - Run the script located at `database/schema.sql`.

### Step 2: Start Spring Boot Backend
Open a terminal in `dressguard-backend`:
```powershell
cd "e:\own Projects\Dress-code\dressguard-backend"
mvn spring-boot:run
```
Backend runs on `http://localhost:8080`.

### Step 3: Start Python FastAPI AI Microservice
Open a second terminal in `dressguard-ai`:
```powershell
cd "e:\own Projects\Dress-code\dressguard-ai"
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```
Microservice runs on `http://localhost:8000` (API Docs at `http://localhost:8000/docs`).

### Step 4: Run Flutter Mobile App
Open a third terminal in `dressguard-mobile`:
```powershell
cd "e:\own Projects\Dress-code\dressguard-mobile"
flutter pub get
flutter run
```

---

## 3. Demo Credentials & Sample Accounts

| Role | Username | Password | Purpose |
| :--- | :--- | :--- | :--- |
| **Staff** | `staff_john` | `password123` | Conduct live dress-code scans & approve/reject violations |
| **Admin** | `admin` | `password123` | Manage dress-code policies and student records |

---

## 4. Mini-Project Demonstration Sequence

1. **Launch App**: Open `dressguard-mobile`. The animated splash screen loads into the Login screen.
2. **Login**: Enter `staff_john` / `password123`.
3. **Dashboard**: Observe real-time metrics (Total Students, Images Analyzed, Compliant count, Pending Reviews).
4. **Student Directory**: Click **Student Directory** to view pre-seeded student records.
5. **AI Detection**:
   - Tap **Start AI Dress Code Scan** (or tap the camera icon on any student).
   - Capture a photo using the camera or pick an image from the gallery.
   - Tap **Analyze Dress Code**.
6. **Result Inspection**:
   - Inspect detected uniform components (`uniform_shirt`, `uniform_trouser`, `id_card`) with confidence scores.
   - If missing uniform elements are detected, the system flags `POTENTIAL_VIOLATION`.
7. **Staff Review & Approval**:
   - Open **Pending Violation Reviews**.
   - Review the candidate violation.
   - Tap **Review Decision**, add staff remarks, and click **Confirm Violation** or **Reject (False Positive)**.
8. **Live Verification**: Return to Dashboard to witness updated statistics reflecting the reviewed violation.

