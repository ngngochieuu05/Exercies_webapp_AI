# Pose Coach (on-device)

- Model: `assets/models/yolov8n-pose.onnx` (input `images` [1,3,640,640], output `output0` [1,56,8400]) - agent C khai báo trong `pubspec.yaml` assets.
- Deps: `flutter_onnxruntime`, `camera` (dưới `# pose deps`). Android cần quyền `CAMERA` và `minSdk >= 24` (yêu cầu của flutter_onnxruntime/camera).
- Dùng: `PoseScreen(onSubmit: (exercise, reps, sets, durationSec) => api.postWorkout(...))`; map `Exercise` -> `exercise_id` ở phía backend/app.
- Hậu xử lý: conf 0.5, IoU 0.7 (giống test_model_yolo.py). Rep: squat góc gối <100 -> >160; push-up góc khuỷu <90 -> >150.
