<template>
  <div class="form-container">
    <h1>{{ formTitle }}</h1>
    <p v-if="formDescription" class="description">{{ formDescription }}</p>
    
    <form @submit.prevent="handleSubmit">
      <div v-for="field in fields" :key="field.id" class="field-group">
        <label :for="field.name">
          {{ field.label }}
          <span v-if="field.required" class="required">*</span>
        </label>

        <!-- Campo de texto / email / teléfono -->
        <input
          v-if="field.type === 'text' || field.type === 'email' || field.type === 'tel'"
          :type="field.type"
          :id="field.name"
          v-model="formData[field.name]"
          :placeholder="field.placeholder"
          @blur="validateField(field)"
        />

        <!-- Textarea -->
        <textarea
          v-else-if="field.type === 'textarea'"
          :id="field.name"
          v-model="formData[field.name]"
          :placeholder="field.placeholder"
          rows="4"
          @blur="validateField(field)"
        ></textarea>

        <!-- Select -->
        <select
          v-else-if="field.type === 'select'"
          :id="field.name"
          v-model="formData[field.name]"
          @change="validateField(field)"
        >
          <option value="">Seleccione una opción</option>
          <option v-for="opt in field.options" :key="opt.value" :value="opt.value">
            {{ opt.label }}
          </option>
        </select>

        <!-- Radio buttons -->
        <div v-else-if="field.type === 'radio'" class="radio-group">
          <label v-for="opt in field.options" :key="opt.value" class="radio-option">
            <input
              type="radio"
              :value="opt.value"
              v-model="formData[field.name]"
              :name="field.name"
              @change="validateField(field)"
            />
            {{ opt.label }}
          </label>
        </div>

        <!-- Checkbox -->
        <div v-else-if="field.type === 'checkbox'" class="checkbox-group">
          <input
            type="checkbox"
            :id="field.name"
            v-model="formData[field.name]"
            @change="validateField(field)"
          />
        </div>

        <!-- Mensaje de error -->
        <span v-if="errors[field.name]" class="error-message">
          {{ errors[field.name] }}
        </span>
      </div>

      <button type="submit" :disabled="isSubmitting">
        {{ isSubmitting ? 'Enviando...' : 'Enviar formulario' }}
      </button>
    </form>

    <!-- Preview de datos enviados -->
    <div v-if="submitted" class="preview">
      <h3>█▓▒­░ Datos enviados:</h3>
      <pre>{{ JSON.stringify(formData, null, 2) }}</pre>
      <button @click="resetForm" class="reset-btn">Nuevo formulario</button>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import axios from 'axios'

const fields = ref([])
const formTitle = ref('')
const formDescription = ref('')
const formData = ref({})
const errors = ref({})
const isSubmitting = ref(false)
const submitted = ref(false)

// Cargar formulario desde la API
onMounted(async () => {
  try {
    const response = await axios.get('http://localhost:7071/api/GetFormulario')
    formTitle.value = response.data.title
    formDescription.value = response.data.description
    fields.value = response.data.fields
    
    // Inicializar formData
    fields.value.forEach(field => {
      if (field.type === 'checkbox') {
        formData.value[field.name] = false
      } else {
        formData.value[field.name] = ''
      }
    })
  } catch (error) {
    console.error('Error cargando formulario:', error)
    alert('█▓▒­░Error al cargar el formulario. Podría faltar el backend http://localhost:7071')
  }
})

// Validar un campo
const validateField = (field) => {
  const value = formData.value[field.name]
  
  if (field.required) {
    if (field.type === 'checkbox') {
      if (!value) {
        errors.value[field.name] = 'Debes aceptar los términos y condiciones'
        return false
      }
    } else if (!value || value === '') {
      errors.value[field.name] = 'Este campo es requerido'
      return false
    }
  }
  
  // Validación específica para email
  if (field.type === 'email' && value) {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
    if (!emailRegex.test(value)) {
      errors.value[field.name] = 'Ingrese un correo electrónico válido'
      return false
    }
  }
  
  // Validación específica para RUT (formato básico chileno)
  if (field.name === 'rut' && value) {
    const rutRegex = /^[0-9]{1,2}\.[0-9]{3}\.[0-9]{3}-[0-9kK]$/
    if (!rutRegex.test(value)) {
      errors.value[field.name] = 'Formato de RUT inválido (ej: 12.345.678-9)'
      return false
    }
  }
  
  delete errors.value[field.name]
  return true
}

// Validar todo el formulario
const validateForm = () => {
  let isValid = true
  fields.value.forEach(field => {
    if (!validateField(field)) {
      isValid = false
    }
  })
  return isValid
}

// Enviar formulario
const handleSubmit = () => {
  if (!validateForm()) {
    alert('█▓▒­░Por favor revise errores en el formulario')
    return
  }
  
  isSubmitting.value = true
  
  // Simular envío (mostrar datos)
  console.log('Datos del formulario:', formData.value)
  
  setTimeout(() => {
    submitted.value = true
    isSubmitting.value = false
    alert('█▓▒­░Formulario enviado con éxito!')
  }, 500)
}

// Resetear formulario
const resetForm = () => {
  submitted.value = false
  formData.value = {}
  errors.value = {}
  
  // Reinicializar valores
  fields.value.forEach(field => {
    if (field.type === 'checkbox') {
      formData.value[field.name] = false
    } else {
      formData.value[field.name] = ''
    }
  })
}
</script>

<style scoped>
.form-container {
  max-width: 600px;
  margin: 0 auto;
  padding: 20px;
  font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
}

.description {
  color: #666;
  margin-bottom: 30px;
  padding-bottom: 10px;
  border-bottom: 1px solid #ddd;
}

.field-group {
  margin-bottom: 20px;
}

label {
  display: block;
  margin-bottom: 5px;
  font-weight: 600;
  color: #333;
}

.required {
  color: #e74c3c;
  margin-left: 4px;
}

input, select, textarea {
  width: 100%;
  padding: 10px 12px;
  border: 1px solid #ddd;
  border-radius: 6px;
  font-size: 14px;
  box-sizing: border-box;
}

input:focus, select:focus, textarea:focus {
  outline: none;
  border-color: #42b883;
  box-shadow: 0 0 0 3px rgba(66, 184, 131, 0.1);
}

.radio-group {
  display: flex;
  gap: 20px;
  flex-wrap: wrap;
  padding: 8px 0;
}

.radio-option {
  display: flex;
  align-items: center;
  font-weight: normal;
  gap: 8px;
  cursor: pointer;
}

.radio-option input {
  width: auto;
  margin: 0;
}

.checkbox-group {
  display: flex;
  align-items: center;
  padding: 8px 0;
}

.checkbox-group input {
  width: auto;
  margin-right: 10px;
  transform: scale(1.2);
  cursor: pointer;
}

.error-message {
  color: #e74c3c;
  font-size: 12px;
  display: block;
  margin-top: 5px;
}

button {
  background-color: #42aab8;
  color: white;
  padding: 12px 24px;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-size: 16px;
  font-weight: 600;
  width: 100%;
}

button:hover:not(:disabled) {
  background-color: #35495e;
}

button:disabled {
  background-color: #ccc;
  cursor: not-allowed;
}

.preview {
  margin-top: 30px;
  padding: 20px;
  background-color: #f0f9f4;
  border-radius: 8px;
  border-left: 4px solid #42b6b8;
}

.preview h3 {
  margin: 0 0 10px 0;
  color: #42b0b8;
}

.preview pre {
  background-color: white;
  padding: 12px;
  border-radius: 6px;
  overflow-x: auto;
  font-size: 12px;
}

.reset-btn {
  background-color: #35495e;
  margin-top: 15px;
  width: auto;
  padding: 8px 16px;
}

.reset-btn:hover {
  background-color: #2c3e50;
}
</style>