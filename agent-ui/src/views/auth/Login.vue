<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElForm, ElFormItem, ElInput, ElButton, ElCheckbox, ElMessage } from 'element-plus'
import { User, Lock } from '@element-plus/icons-vue'
import { useUserStore } from '@/stores/user'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()

const formRef = ref()
const loading = ref(false)

const form = reactive({
  username: 'admin',
  password: 'admin123',
  remember: true,
})

const rules = {
  username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, message: '密码长度至少 6 位', trigger: 'blur' },
  ],
}

async function onSubmit() {
  if (!formRef.value) return
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return

  loading.value = true
  try {
    await userStore.login({
      username: form.username,
      password: form.password,
      remember: form.remember,
    })
    ElMessage.success('登录成功')
    const redirect = (route.query.redirect as string) || '/dashboard'
    router.push(redirect)
  } catch (err) {
    console.error('[login] failed', err)
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="login-form">
    <h2 class="form-title">账户登录</h2>
    <p class="form-subtitle">使用您的账户登录 My AI Platform</p>
    <ElForm ref="formRef" :model="form" :rules="rules" size="large" @submit.prevent="onSubmit">
      <ElFormItem prop="username">
        <ElInput
          v-model="form.username"
          placeholder="用户名 / 邮箱"
          :prefix-icon="User"
          autocomplete="username"
        />
      </ElFormItem>
      <ElFormItem prop="password">
        <ElInput
          v-model="form.password"
          type="password"
          placeholder="密码"
          :prefix-icon="Lock"
          show-password
          autocomplete="current-password"
          @keyup.enter="onSubmit"
        />
      </ElFormItem>
      <div class="form-actions">
        <ElCheckbox v-model="form.remember">记住我</ElCheckbox>
        <a href="#" class="forgot-link">忘记密码?</a>
      </div>
      <ElButton
        type="primary"
        :loading="loading"
        size="large"
        class="submit-btn"
        native-type="submit"
        @click="onSubmit"
      >
        登录
      </ElButton>
      <div class="form-footer">
        还没有账号? <a href="#">立即注册</a>
      </div>
    </ElForm>
  </div>
</template>

<style scoped lang="scss">
.login-form {
  width: 100%;
}
.form-title {
  font-size: 22px;
  font-weight: 600;
  margin: 0 0 6px;
  color: $text-primary;
}
.form-subtitle {
  font-size: 14px;
  color: $text-secondary;
  margin: 0 0 24px;
}
.form-actions {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}
.forgot-link {
  font-size: 13px;
  color: $primary-color;
}
.submit-btn {
  width: 100%;
  height: 44px;
  font-size: 15px;
  font-weight: 500;
}
.form-footer {
  text-align: center;
  font-size: 13px;
  color: $text-secondary;
  margin-top: 16px;
}
</style>
