# ONNX Runtime gọi ngược vào các lớp Java qua JNI; R8 xóa chúng thì app crash khi chạy model (release).
-keep class ai.onnxruntime.** { *; }
-dontwarn ai.onnxruntime.**
