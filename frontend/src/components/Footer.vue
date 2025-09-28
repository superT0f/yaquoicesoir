<template>
  <footer class="app-footer mt-5">
    <div class="container">
      <div class="footer-content text-center">
        <p class="footer-text">
          <span class="made-with">Fait avec</span>
          <span class="heart">❤️</span>
          <span class="by">par</span>
          <a href="https://gitlab.com/SuperT0f/yaquoicesoir" 
             target="_blank" 
             rel="noopener noreferrer" 
             class="gitlab-link">
            <i class="bi bi-gitlab"></i>
            SuperT0f/yaquoicesoir
          </a>
        </p>
        <p class="footer-subtext">
          Découvrez ce qui passe à la télé ce soir
        </p>
      </div>
    </div>
  </footer>
</template>

<script>
export default {
  name: 'Footer'
}
</script>

<style scoped>
.app-footer {
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(10px);
  border-radius: 15px;
  padding: 20px;
  margin-top: auto;
  box-shadow: 0 -4px 20px rgba(0, 0, 0, 0.1);
  border-top: 1px solid rgba(255, 255, 255, 0.5);
}

.footer-content {
  color: #6c757d;
}

.footer-text {
  font-size: 1.1em;
  margin-bottom: 5px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-wrap: wrap;
  gap: 8px;
}

.made-with {
  font-weight: 500;
}

.heart {
  color: #e25555;
  animation: heartbeat 2s infinite;
  display: inline-block;
}

.by {
  margin-left: 5px;
}

.gitlab-link {
  color: #fc6d26;
  text-decoration: none;
  font-weight: 600;
  transition: all 0.3s ease;
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 5px 10px;
  border-radius: 8px;
  background: rgba(252, 109, 38, 0.1);
}

.gitlab-link:hover {
  color: #fff;
  background: #fc6d26;
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(252, 109, 38, 0.3);
  text-decoration: none;
}

.footer-subtext {
  font-size: 0.9em;
  color: #8a8a8a;
  margin-bottom: 0;
  font-style: italic;
}

/* Animation de battement de cœur */
@keyframes heartbeat {
  0% {
    transform: scale(1);
  }
  5% {
    transform: scale(1.1);
  }
  10% {
    transform: scale(1);
  }
  15% {
    transform: scale(1.2);
  }
  50% {
    transform: scale(1);
  }
  100% {
    transform: scale(1);
  }
}

/* Responsive */
@media (max-width: 768px) {
  .footer-text {
    flex-direction: column;
    gap: 5px;
  }
  
  .app-footer {
    padding: 15px;
  }
  
  .footer-text {
    font-size: 1em;
  }
}
</style>