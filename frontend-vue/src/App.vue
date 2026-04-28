<template>
  <div id="app">
    <DynamicForm /> 
  </div>
</template>

<script setup>
import DynamicForm from './components/DynamicForm.vue'
</script>

<style>
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

body {
  background: linear-gradient(135deg, #a0ceff 0%, #25378e 100%);
  min-height: 100vh;
  font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
}

#app {
  min-height: 100vh;
  padding: 40px 20px;
}
</style>