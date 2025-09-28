<template>
    <div class="table-view">
        <!-- Compact Header with Date and Filters Dropdown -->
        <div class="compact-header mb-4"  v-show="showFilters">
            <div class="d-flex justify-content-between align-items-center">
                <div class="d-flex gap-2">
                    <div class="date-picker">
                        <input type="date" v-model="selectedDate" class="form-control form-control-sm">
                    </div>
                    <div class="dropdown">
                        <button class="btn btn-outline-primary btn-sm dropdown-toggle" type="button" 
                                @click="toggleFilters" :aria-expanded="showFilters.toString()">
                            <i class="bi bi-funnel"></i> Filtres
                        </button>
                        <div class="dropdown-menu dropdown-menu-end p-3 filters-dropdown" v-show="showFilters">
                            <h6 class="dropdown-header"  v-show="showFilters">🎬 Sélection des chaînes</h6>
                            
                            <div class="d-flex flex-wrap gap-2 mb-3"  v-show="showFilters">
                                <button @click="selectAllChannels" class="btn btn-sm btn-outline-primary">
                                    Toutes
                                </button>
                                <button @click="deselectAllChannels" class="btn btn-sm btn-outline-secondary">
                                    Aucune
                                </button>
                                <button @click="selectPopularChannels" class="btn btn-sm btn-outline-success">
                                    Populaires
                                </button>
                            </div>

                            <!-- Channels Grid -->
                            <div class="channels-grid mb-3"  v-show="showFilters">
                                <div v-for="channel in channels" :key="channel.id" class="channel-checkbox">
                                    <input type="checkbox" :id="'channel-' + channel.id" 
                                           v-model="selectedChannels" :value="channel.id" class="btn-check">
                                    <label :for="'channel-' + channel.id"
                                           class="btn btn-outline-primary d-flex align-items-center channel-label"
                                           :class="{ 'active': selectedChannels.includes(channel.id) }">
                                        <img :src="getChannelIcon(channel.id)" :alt="channel.name"
                                             class="channel-icon" :class="getExtraClassByChannelID(channel.id)">
                                        <span class="channel-name ms-2">{{ channel.name }}</span>
                                    </label>
                                </div>
                            </div>

                            <div class="d-grid gap-2"  v-show="showFilters">
                                <button @click="applyFilters" class="btn btn-success btn-sm">
                                    <i class="bi bi-arrow-clockwise"></i> Actualiser
                                </button>
                                <button @click="resetFilters" class="btn btn-outline-secondary btn-sm">
                                    <i class="bi bi-arrow-counterclockwise"></i> Réinitialiser
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <p class="text-muted mb-0 mt-2">Programmes du {{ formatDisplayDate(selectedDate) }}</p>
        </div>

        <!-- Loading State -->
        <div v-if="loading" class="loading-container text-center py-5">
            <div class="spinner-border text-primary" style="width: 3rem; height: 3rem;" role="status">
                <span class="visually-hidden">Chargement...</span>
            </div>
            <p class="mt-3 text-muted">Chargement des programmes...</p>
        </div>

        <!-- Program Grid -->
        <div v-else class="program-grid">
            <div class="row g-3">
                <div v-for="channel in filteredChannels" :key="channel.id" class="col-12">
                    <div class="channel-section">
                        <!-- Channel Header -->
                        <div class="channel-header d-flex align-items-center mb-2">
                            <img :src="getChannelIcon(channel.id)" :alt="channel.name" 
                                 class="channel-icon-lg me-3" :class="getExtraClassByChannelID(channel.id)">
                            <!-- <h4 class="mb-0">{{ channel.name }}</h4> -->
                        </div>

                        <!-- Prime Time Programs -->
                        <div class="prime-time-row">
                            <div v-for="pt in 3" :key="pt" class="prime-time-slot">
                                <div class="program-cards">
                                    <div v-for="programme in getProgrammesForChannelAndPrimeTime(channel.id, pt)"
                                         :key="programme.start_time + '_' + pt" 
                                         class="program-card">
                                        
                                        <!-- Program Image -->
                                        <div class="program-image-container">
                                            <img :src="getProgrammeImage(programme)" :alt="programme.title" 
                                                 class="program-image" 
                                                 @error="handleImageError(programme, $event)">
                                            <div class="program-time-badge">
                                                {{ formatTime(programme.start_time) }}
                                            </div>
                                            <div class="program-duration-badge">
                                                {{ programme.duration_minutes }}min
                                            </div>
                                        </div>

                                        <!-- Program Content -->
                                        <div class="program-content">
                                            <h5 class="program-title">{{ programme.title }}</h5>
                                            
                                            <div class="program-meta">
                                                <span class="program-category badge" 
                                                      :class="getCategoryClass(programme.category_type)">
                                                    {{ programme.category }}
                                                </span>
                                                <span v-if="programme.rating" class="program-rating badge bg-warning text-dark">
                                                    {{ programme.rating }}
                                                </span>
                                            </div>

                                            <p class="program-description">
                                                {{ truncateDescription(programme.description, 150) }}
                                            </p>

                                            <div class="program-footer">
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

                                    <!-- No Program Placeholder -->
                                    <div v-if="getProgrammesForChannelAndPrimeTime(channel.id, pt).length === 0"
                                         class="no-program-card">
                                        <div class="no-program-content">
                                            <i class="bi bi-eye-slash"></i>
                                            <p>Aucun programme</p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</template>

<script>
export default {
    name: 'TableView',
    data() {
        return {
            selectedDate: new Date().toISOString().split('T')[0],
            selectedChannels: [],
            programmes: [],
            loading: false,
            showFilters: false, // New property to control filter visibility
            channels: [
                { id: 'TF1.fr', name: 'TF1', popular: true },
                { id: 'France2.fr', name: 'France 2', popular: true },
                { id: 'France3.fr', name: 'France 3', popular: false },
                { id: 'CanalPlus.fr', name: 'Canal+', popular: true },
                { id: 'Arte.fr', name: 'Arte', popular: false },
                { id: 'M6.fr', name: 'M6', popular: true },
                { id: 'TMC.fr', name: 'TMC', popular: true }
            ],
            placeholderImages: {
                film: '/assets/placeholders/film.jpg',
                series: '/assets/placeholders/series.jpg',
                sport: '/assets/placeholders/sport.jpg',
                documentary: '/assets/placeholders/documentary.jpg',
                news: '/assets/placeholders/news.jpg',
                default: '/assets/placeholders/default.jpg'
            }
        }
    },
    computed: {
        filteredChannels() {
            if (this.selectedChannels.length === 0) {
                return this.channels;
            }
            return this.channels.filter(channel =>
                this.selectedChannels.includes(channel.id)
            );
        }
    },
    mounted() {
        this.selectedChannels = this.channels.map(channel => channel.id);
        this.loadAllProgrammes();
        
        // Close filters when clicking outside
        document.addEventListener('click', this.handleClickOutside);
    },
    beforeUnmount() {
        document.removeEventListener('click', this.handleClickOutside);
    },
    methods: {
        toggleFilters() {
            this.showFilters = !this.showFilters;
        },
        
        handleClickOutside(event) {
            const filtersDropdown = document.querySelector('.filters-dropdown');
            const filterButton = document.querySelector('.dropdown-toggle');
            
            if (filtersDropdown && filterButton && 
                !filtersDropdown.contains(event.target) && 
                !filterButton.contains(event.target)) {
                this.showFilters = false;
            }
        },
        
        applyFilters() {
            this.showFilters = false;
            this.loadAllProgrammes();
        },
        
        getExtraClassByChannelID(channelId) {
            const extra = {
                'France2.fr': 'background-dark',
                'France3.fr': 'background-dark',
            };
            return extra[channelId] || '';
        },
        
        getChannelIcon(channelId) {
            const channelIcons = {
                'TF1.fr': '/assets/channels/tf1.png',
                'France2.fr': '/assets/channels/france2.png',
                'France3.fr': '/assets/channels/france3.png',
                'CanalPlus.fr': '/assets/channels/canalplus.png',
                'Arte.fr': '/assets/channels/arte.png',
                'M6.fr': '/assets/channels/m6.png',
                'TMC.fr': '/assets/channels/tmc.png'
            };
            return channelIcons[channelId] || '/assets/channels/placeholder.png';
        },
        
        getProgrammeImage(programme) {
            if (programme.program_icon_url) {
                return programme.program_icon_url;
            }
            return this.placeholderImages[programme.category_type] || this.placeholderImages.default;
        },
        
        handleImageError(programme, event) {
            event.target.src = this.placeholderImages[programme.category_type] || this.placeholderImages.default;
        },
        
        getCategoryClass(categoryType) {
            const classes = {
                film: 'bg-danger',
                series: 'bg-primary',
                sport: 'bg-success',
                documentary: 'bg-info',
                news: 'bg-secondary',
                default: 'bg-dark'
            };
            return classes[categoryType] || 'bg-dark';
        },
        
        async loadAllProgrammes() {
            this.loading = true;
            try {
                const response = await fetch(
                    `https://yaquoicesoir.prigent.site/api/programmes.php?date=${this.selectedDate}`
                );
                const data = await response.json();
                this.programmes = data.programmes || [];
            } catch (error) {
                console.error('Erreur de chargement:', error);
                this.programmes = [];
            }
            this.loading = false;
        },
        
        getProgrammesForChannelAndPrimeTime(channelId, primeTime) {
            return this.programmes.filter(prog => 
                prog.channel_id === channelId && prog.prime_time_slot === primeTime
            );
        },
        
        formatTime(dateTime) {
            return new Date(dateTime).toLocaleTimeString('fr-FR', {
                hour: '2-digit',
                minute: '2-digit'
            });
        },
        
        formatDisplayDate(dateString) {
            return new Date(dateString).toLocaleDateString('fr-FR', {
                weekday: 'long',
                year: 'numeric',
                month: 'long',
                day: 'numeric'
            });
        },
        
        truncateDescription(description, maxLength = 120) {
            if (!description) return 'Aucune description disponible';
            return description.length > maxLength ?
                description.substring(0, maxLength) + '...' : description;
        },
        
        selectAllChannels() {
            this.selectedChannels = this.channels.map(channel => channel.id);
        },

        deselectAllChannels() {
            this.selectedChannels = [];
        },

        selectPopularChannels() {
            this.selectedChannels = this.channels
                .filter(channel => channel.popular)
                .map(channel => channel.id);
        },

        resetFilters() {
            this.selectedDate = new Date().toISOString().split('T')[0];
            this.selectAllChannels();
            this.showFilters = false;
            this.loadAllProgrammes();
        }
    }
}
</script>

<style scoped>
.table-view {
    background: white;
    border-radius: 15px;
    padding: 20px;
    box-shadow: 0 8px 25px rgba(0, 0, 0, 0.1);
}

.compact-header {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: white;
    padding: 20px;
    border-radius: 12px;
    margin: -20px -20px 20px -20px;
}

.compact-header h2 {
    color: white;
    text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
}

.date-picker input {
    border: none;
    border-radius: 8px;
    padding: 8px 12px;
}

.filters-dropdown {
    min-width: 350px;
    display: block !important; /* Override Bootstrap if needed */
}

.channels-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(140px, 1fr));
    gap: 8px;
    max-height: 300px;
    overflow-y: auto;
}

.channel-checkbox input {
    display: none;
}

.channel-label {
    width: 100%;
    text-align: left;
    transition: all 0.3s ease;
    padding: 8px;
    border-radius: 8px;
}

.channel-label:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 8px rgba(0, 0, 0, 0.15);
}

.channel-label.active {
    background-color: #0d6efd;
    color: white;
    border-color: #0d6efd;
}

.channel-icon {
    width: 24px;
    height: 24px;
    object-fit: contain;
}

.channel-icon.background-dark {
    background-color: lightgray;
    border-radius: 4px;
}

.channel-name {
    font-size: 0.9em;
    font-weight: 500;
}

/* Channel Sections */
.channel-section {
    background: #f8f9fa;
    border-radius: 12px;
    padding: 20px;
    margin-bottom: 20px;
    border: 1px solid #e9ecef;
}

.channel-header {
    padding-bottom: 15px;
    border-bottom: 2px solid #dee2e6;
}

.channel-icon-lg {
    width: 60px;
    height: 40px;
    object-fit: contain;
    border-radius: 6px;
}

.channel-icon-lg.background-dark {
    background-color: lightgray;
}

/* Prime Time Layout */
.prime-time-row {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 20px;
}

.program-cards {
    min-height: 200px;
}

/* Program Cards */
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

/* No Program Card */
.no-program-card {
    background: #f8f9fa;
    border: 2px dashed #dee2e6;
    border-radius: 12px;
    height: 100%;
    display: flex;
    align-items: center;
    justify-content: center;
    min-height: 200px;
}

.no-program-content {
    text-align: center;
    color: #6c757d;
}

.no-program-content i {
    font-size: 2em;
    margin-bottom: 10px;
    display: block;
}

/* Loading */
.loading-container {
    background: #f8f9fa;
    border-radius: 10px;
    margin: 20px 0;
}

/* Responsive */
@media (max-width: 1200px) {
    .prime-time-row {
        grid-template-columns: 1fr;
        gap: 15px;
    }
    
    .channels-grid {
        grid-template-columns: repeat(auto-fit, minmax(120px, 1fr));
    }
}

@media (max-width: 768px) {
    .compact-header {
        padding: 15px;
    }
    
    .compact-header .d-flex {
        flex-direction: column;
        gap: 15px;
    }
    
    .filters-dropdown {
        min-width: 280px;
    }
    
    .channel-section {
        padding: 15px;
    }
    
    .program-image-container {
        height: 150px;
    }
}
</style>