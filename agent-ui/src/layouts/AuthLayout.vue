<script setup lang="ts">
import { RouterView } from 'vue-router'
</script>

<template>
  <div class="auth-layout">
    <div class="auth-bg" />
    <div class="auth-content">
      <div class="auth-header">
        <img
          src="data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'><circle cx='16' cy='16' r='14' fill='%23409eff'/><text x='16' y='22' text-anchor='middle' font-size='18' fill='white' font-family='sans-serif'>A</text></svg>"
          alt="logo"
          class="auth-logo"
        />
        <h1 class="auth-title">My AI Platform</h1>
        <p class="auth-subtitle">AI Agent orchestration & workflow platform</p>
      </div>
      <div class="auth-card">
        <RouterView />
      </div>
      <div class="auth-footer">
        © {{ new Date().getFullYear() }} My AI Platform · Powered by Vue 3 + Vite
      </div>
    </div>
  </div>
</template>

<style scoped lang="scss">
.auth-layout {
  position: relative;
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #1d4ed8 0%, #06b6d4 100%);
  overflow: hidden;
}
.auth-bg {
  position: absolute;
  inset: 0;
  background: radial-gradient(
      circle at 20% 20%,
      rgba(255, 255, 255, 0.15) 0%,
      transparent 40%
    ),
    radial-gradient(
      circle at 80% 80%,
      rgba(255, 255, 255, 0.1) 0%,
      transparent 50%
    );
  pointer-events: none;
}
.auth-content {
  position: relative;
  width: 100%;
  max-width: 420px;
  padding: 32px;
}
.auth-header {
  text-align: center;
  margin-bottom: 24px;
  color: #fff;
}
.auth-logo {
  width: 56px;
  height: 56px;
  margin-bottom: 12px;
}
.auth-title {
  font-size: 28px;
  font-weight: 700;
  margin: 0 0 6px;
}
.auth-subtitle {
  font-size: 14px;
  opacity: 0.85;
  margin: 0;
}
.auth-card {
  background: #fff;
  border-radius: 12px;
  padding: 32px;
  box-shadow: 0 12px 40px rgba(0, 0, 0, 0.2);
}
.auth-footer {
  text-align: center;
  color: rgba(255, 255, 255, 0.8);
  font-size: 12px;
  margin-top: 16px;
}
</style>
