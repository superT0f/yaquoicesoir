<template>
  <div class="loading-container text-center py-5">
    <div class="loading-content">
      <div class="spinner-container">
        <div class="spinner-border text-primary" role="status">
          <span class="visually-hidden">Chargement...</span>
        </div>
      </div>
      <p class="loading-text mt-3">{{ loadingText }}</p>
      <div class="loading-details" v-if="showDetails">
        <small class="text-muted">Chargement des programmes TV...</small>
      </div>
    </div>
  </div>
</template>

<script>
export default {
  name: 'LoadingState',
  props: {
    loadingText: {
      type: String,
      default: 'Chargement des programmes...'
    },
    showDetails: {
      type: Boolean,
      default: true
    }
  }
};
</script>

<style scoped>
.loading-container {
  background: #f8f9fa;
  border-radius: 10px;
  margin: 20px 0;
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: center;
  flex: 1;
  min-height: 300px;
}

.loading-content {
  max-width: 300px;
  width: 100%;
}

.spinner-container {
  display: flex;
  justify-content: center;
  margin-bottom: 1rem;
}

.spinner-border {
  width: 3rem;
  height: 3rem;
  border-width: 0.2em;
  animation: spinner-rotate 1s linear infinite, pulse 2s ease-in-out infinite;
}

.loading-text {
  color: #6c757d;
  font-weight: 500;
  font-size: 1.1em;
  margin-bottom: 0.5rem;
}

.loading-details {
  opacity: 0.8;
}

/* Enhanced spinner animation */
@keyframes spinner-rotate {
  0% {
    transform: rotate(0deg);
  }
  100% {
    transform: rotate(360deg);
  }
}

@keyframes pulse {
  0%, 100% {
    opacity: 1;
  }
  50% {
    opacity: 0.7;
  }
}

/* Dark mode support */
@media (prefers-color-scheme: dark) {
  .loading-container {
    background: rgba(255, 255, 255, 0.05);
  }
  
  .loading-text {
    color: #adb5bd;
  }
}

/* Mobile optimization */
@media (max-width: 768px) {
  .loading-container {
    min-height: 200px;
    padding: 2rem 1rem;
  }
  
  .spinner-border {
    width: 2.5rem;
    height: 2.5rem;
  }
  
  .loading-text {
    font-size: 1em;
  }
}

/* Accessibility improvements */
.visually-hidden {
  position: absolute;
  width: 1px;
  height: 1px;
  padding: 0;
  margin: -1px;
  overflow: hidden;
  clip: rect(0, 0, 0, 0);
  white-space: nowrap;
  border: 0;
}
</style>