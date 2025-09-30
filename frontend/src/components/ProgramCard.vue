<template>
  <div class="program-card" :class="{ 'program-card-mobile': isMobile }">
    <div class="program-image-container" :class="{ 'program-image-container-mobile': isMobile }">
      <img :src="programmeImage" :alt="programme.title" 
           class="program-image" :class="{ 'program-image-mobile': isMobile }"
           @error="handleImageError">
      <div class="program-time-badge" :class="{ 'program-time-badge-mobile': isMobile }">
        {{ formatTime(programme.start_time) }}
      </div>
      <div class="program-duration-badge" :class="{ 'program-duration-badge-mobile': isMobile }">
        {{ programme.duration_minutes }}min
      </div>
    </div>

    <div class="program-content" :class="{ 'program-content-mobile': isMobile }">
      <h5 class="program-title" :class="{ 'program-title-mobile': isMobile }">{{ programme.title }}</h5>
      
      <div class="program-meta" :class="{ 'program-meta-mobile': isMobile }">
        <span class="program-category badge" 
              :class="getCategoryClass(programme.category_type)">
          {{ programme.category }}
        </span>
        <span v-if="programme.rating" class="program-rating badge bg-warning text-dark">
          {{ programme.rating }}
        </span>
      </div>

      <p class="program-description" :class="{ 'program-description-mobile': isMobile }">
        {{ truncateDescription(programme.description, isMobile ? 120 : 150) }}
      </p>

      <div class="program-footer" :class="{ 'program-footer-mobile': isMobile }">
        <small class="text-muted">
          {{ formatTime(programme.start_time) }} - {{ formatTime(programme.stop_time) }}
        </small>
        <span class="importance-badge" 
              :title="'Score: ' + programme.importance_score">
          ⭐ {{ Math.round(programme.importance_score) }}
        </span>
      </div>
    </div>
  </div>
</template>

<script>
import { formatTime, truncateDescription } from '../utils/dateUtils';
import { getProgrammeImage, handleImageError, placeholderImages } from '../utils/imageUtils';
import { getCategoryClass } from '../utils/channelUtils';

export default {
  name: 'ProgramCard',
  props: {
    programme: Object,
    isMobile: Boolean
  },
  data() {
    return {
      placeholderImages
    };
  },
  computed: {
    programmeImage() {
      return getProgrammeImage(this.programme, this.placeholderImages);
    }
  },
  methods: {
    formatTime,
    truncateDescription,
    getCategoryClass,
    handleImageError(event) {
      handleImageError(this.programme, event, this.placeholderImages);
    }
  }
};
</script>

<style scoped>
/* Shared styles for both mobile and desktop */
.program-image-container {
  position: relative;
  height: 200px;
  overflow: hidden;
}

.program-image {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.3s ease;
}

.program-card:hover .program-image {
  transform: scale(1.05);
}

.program-time-badge {
  position: absolute;
  top: 10px;
  left: 10px;
  background: rgba(0, 0, 0, 0.8);
  color: white;
  padding: 4px 8px;
  border-radius: 6px;
  font-size: 0.8em;
  font-weight: bold;
}

.program-duration-badge {
  position: absolute;
  top: 10px;
  right: 10px;
  background: rgba(52, 152, 219, 0.9);
  color: white;
  padding: 4px 8px;
  border-radius: 6px;
  font-size: 0.8em;
  font-weight: bold;
}

.program-content {
  padding: 15px;
  flex-grow: 1;
  display: flex;
  flex-direction: column;
}

.program-title {
  font-size: 1.1em;
  font-weight: bold;
  color: #2c3e50;
  margin-bottom: 10px;
  line-height: 1.3;
}

.program-meta {
  margin-bottom: 10px;
}

.program-description {
  font-size: 0.9em;
  color: #555;
  line-height: 1.4;
  flex-grow: 1;
  margin-bottom: 15px;
}

.program-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-top: auto;
}

.importance-badge {
  background: #f39c12;
  color: white;
  padding: 2px 8px;
  border-radius: 12px;
  font-size: 0.8em;
  font-weight: bold;
}

/* Mobile specific styles */
.program-card-mobile {
  background: white;
  border-radius: 12px;
  overflow: hidden;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.program-image-container-mobile {
  height: 180px;
}

.program-time-badge-mobile {
  font-size: 0.8em;
  font-weight: normal;
}

.program-duration-badge-mobile {
  font-size: 0.8em;
  font-weight: normal;
}

.program-content-mobile {
  padding: 15px;
}

.program-title-mobile {
  font-size: 1em;
  margin-bottom: 8px;
}

.program-meta-mobile {
  margin-bottom: 8px;
}

.program-description-mobile {
  font-size: 0.85em;
  margin-bottom: 10px;
}

.program-footer-mobile {
  font-size: 0.8em;
}

/* Desktop specific styles */
.program-card {
  background: white;
  border-radius: 12px;
  overflow: hidden;
  box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
  transition: all 0.3s ease;
  height: 100%;
  display: flex;
  flex-direction: column;
}

.program-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
}
</style>