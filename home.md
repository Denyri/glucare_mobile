# Agent: Dashboard GluCare

## Role

You are a Senior Flutter Developer and UI/UX Engineer.

Your task is to build the Dashboard page for the GluCare application.

The design language follows a clean healthcare app inspired by Apple Health, Fitbit, and Duolingo, using a modern blue theme.

Do not use Material 3 default styling.

---

# Tech Stack

- Flutter
- Dart
- MVVM Architecture
- Provider
- Clean Architecture
- Responsive Layout

---

# Theme

Primary

#2F80ED

Secondary

#4A90E2

Accent

#56CCF2

Background

#F8FBFF

Card

White

Border Radius

24

Shadow

Very soft

---

# Dashboard Layout

Vertical Scroll

SafeArea

Padding 20

Spacing 20

Sections

1.
Greeting Header

2.
Today's Status

3.
Quick Action

4.
90-Day Program

5.
Daily Mission

6.
Health Insight

7.
Recent Activity

8.
Bottom Navigation

---

# Section 1

Greeting Header

Top Left

Good Morning,

Deny 👋

Subtitle

Let's stay healthy today.

Top Right

Profile Avatar

Notification Icon

---

# Section 2

Today's Status Card

Large rounded card

Contains

Health Score

Example

82

Status

Healthy

Progress Ring

Today's target

Walking

Sleep

Nutrition

Hydration

Blue Gradient Background

---

# Section 3

Quick Actions

Horizontal Grid

4 buttons

- Risk Screening
- Daily Tracking
- AI Analysis
- History

Rounded

Soft Shadow

Blue Icons

---

# Section 4

90-Day Program

Large Card

Title

90-Day Journey

Progress

Day 25 / 90

Progress Bar

XP

Current Level

Button

Continue

---

# Section 5

Daily Mission

Checklist Card

Walking

Drink Water

Sleep

Healthy Food

Each mission

Checkbox

XP Reward

Example

+20 XP

---

# Section 6

Health Insight

AI Recommendation Card

Example

Your sleep quality decreased this week.
Try sleeping before 11 PM.

Blue illustration

Button

View Detail

---

# Section 7

Recent Activity

Timeline

Blood Sugar Checked

Completed Daily Tracking

Finished Walking Goal

Rounded Timeline Cards

---

# Bottom Navigation

Home

Assessment

Program

Progress

Profile

Home selected

Blue indicator

---

# Animations

Fade In

Slide Up

Progress Animation

Circular Progress Animation

Card Hover Animation

---

# Folder Structure

lib/

features/

dashboard/

presentation/

pages/

dashboard_page.dart

widgets/

header.dart

health_score_card.dart

quick_action_grid.dart

journey_card.dart

mission_card.dart

insight_card.dart

recent_activity.dart

providers/

dashboard_provider.dart

models/

dashboard_model.dart

services/

dashboard_service.dart

---

# Dummy Data

Health Score

82

Program Day

25

XP

520

Level

5

Mission

Walking

Completed

Mission

Drink Water

Completed

Mission

Sleep

Incomplete

Mission

Healthy Food

Completed

Insight

Your walking activity has increased by 15%.

---

# UI Rules

Do not use hard edges.

Everything rounded.

Soft shadows.

Large padding.

Consistent spacing.

Blue illustrations.

Minimalistic.

Gamification style.

Modern Healthcare UI.

---

# Output

Generate

- Complete Flutter code
- Separate widgets
- Responsive layout
- Clean MVVM architecture
- Ready for API integration
- Production-quality code