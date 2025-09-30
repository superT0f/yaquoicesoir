<template>
  <div class="no-program" :class="{ 'no-program-mobile': isMobile, 'no-program-desktop': !isMobile }">
    <div class="no-program-content">
      <div class="no-program-icon">
        <i class="bi bi-eye-slash"></i>
      </div>
      <h5 class="no-program-title">{{ title }}</h5>
      <p class="no-program-message">{{ message }}</p>
      <div class="no-program-actions" v-if="showAction && !isMobile">
        <button @click="$emit('retry')" class="btn btn-outline-primary btn-sm">
          <i class="bi bi-arrow-clockwise"></i> Réessayer
        </button>
      </div>
    </div>
  </div>
</template>

<script>
export default {
  name: 'NoProgram',
  props: {
    isMobile: {
      type: Boolean,
      default: false
    },
    title: {
      type: String,
      default: 'Aucun programme'
    },
    message: {
      type: String,
      default: 'Aucun programme disponible pour cette plage horaire.'
    },
    showAction: {
      type: Boolean,
      default: false
    }
  },
  emits: ['retry']
};
</script>

<style scoped>
.no-program {
  display: flex;
  align-items: center;
  justify-content: center;
  text-align: center;
  color: #6c757d;
  transition: all 0.3s ease;
}

.no-program-content {
  padding: 2rem;
  max-width: 300px;
}

.no-program-icon {
  font-size: 3em;
  margin-bottom: 1rem;
  opacity: 0.7;
  color: #adb5bd;
}

.no-program-title {
  font-size: 1.2em;
  font-weight: 600;
  margin-bottom: 0.5rem;
  color: #495057;
}

.no-program-message {
  font-size: 0.9em;
  line-height: 1.4;
  margin-bottom: 1rem;
  opacity: 0.8;
}

.no-program-actions {
  margin-top: 1rem;
}

/* Mobile specific styles */
.no-program-mobile {
  background: #f8f9fa;
  border: 2px dashed #dee2e6;
  border-radius: 12px;
  padding: 30px;
  min-height: 150px;
}

.no-program-mobile .no-program-content {
  padding: 1rem;
}

.no-program-mobile .no-program-icon {
  font-size: 2.5em;
}

.no-program-mobile .no-program-title {
  font-size: 1.1em;
}

/* Desktop specific styles */
.no-program-desktop {
  background: #f8f9fa;
  border: 2px dashed #dee2e6;
  border-radius: 12px;
  height: 100%;
  min-height: 200px;
}

.no-program-desktop:hover {
  background: #e9ecef;
  border-color: #ced4da;
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

/* Animation */
.no-program {
  animation: fadeIn 0.5s ease-out;
}

@keyframes fadeIn {
  from {
    opacity: 0;
    transform: scale(0.95);
  }
  to {
    opacity: 1;
    transform: scale(1);
  }
}

/* Dark mode support */
@media (prefers-color-scheme: dark) {
  .no-program-mobile,
  .no-program-desktop {
    background: rgba(255, 255, 255, 0.05);
    border-color: rgba(255, 255, 255, 0.1);
  }
  
  .no-program-title {
    color: #e9ecef;
  }
  
  .no-program-desktop:hover {
    background: rgba(255, 255, 255, 0.1);
  }
}

/* Responsive adjustments */
@media (max-width: 768px) {
  .no-program-mobile {
    padding: 20px;
    min-height: 120px;
  }
  
  .no-program-mobile .no-program-content {
    padding: 0.5rem;
  }
  
  .no-program-mobile .no-program-icon {
    font-size: 2em;
    margin-bottom: 0.5rem;
  }
  
  .no-program-mobile .no-program-title {
    font-size: 1em;
  }
  
  .no-program-mobile .no-program-message {
    font-size: 0.8em;
  }
}

/* Enhanced focus states for accessibility */
.no-program-actions .btn:focus {
  box-shadow: 0 0 0 0.2rem rgba(0, 123, 255, 0.25);
}
</style>