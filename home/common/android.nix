{ pkgs, ... }:
{
  # Android SDK 位置（Android Studio 首次启动会往这里装 SDK 组件）
  home.sessionVariables = {
    ANDROID_HOME = "\${HOME}/Android/Sdk";
    ANDROID_SDK_ROOT = "\${HOME}/Android/Sdk";
  };

  # Gradle 依赖走阿里云镜像（加速 Android 构建）
  home.file.".gradle/init.gradle".text = ''
    // 阿里云 Maven 镜像：加速 Google / Maven Central / Gradle Plugin 依赖下载
    allprojects {
        buildscript {
            repositories {
                maven { url 'https://maven.aliyun.com/repository/public' }
                maven { url 'https://maven.aliyun.com/repository/google' }
                maven { url 'https://maven.aliyun.com/repository/gradle-plugin' }
                maven { url 'https://maven.aliyun.com/repository/central' }
            }
        }
        repositories {
            maven { url 'https://maven.aliyun.com/repository/public' }
            maven { url 'https://maven.aliyun.com/repository/google' }
            maven { url 'https://maven.aliyun.com/repository/gradle-plugin' }
            maven { url 'https://maven.aliyun.com/repository/central' }
            maven { url 'https://maven.aliyun.com/repository/jcenter' }
        }
    }
  '';
}
