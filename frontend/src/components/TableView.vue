<template>
    <div class="table-view">
        <div class="controls-card mb-4">
            <div class="card">
                <div class="card-header bg-primary text-white">
                    <h5 class="mb-0">📺 Filtres des programmes</h5>
                </div>
                <div class="card-body">
                    <div class="row g-3 align-items-end">
                        <div class="col-md-3">
                            <label class="form-label fw-bold">📅</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-calendar"></i></span>
                                <input type="date" v-model="selectedDate" class="form-control">
                            </div>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-bold">🎬 Chaînes TV</label>
                            <div class="d-flex flex-wrap gap-2 mb-2">
                                <button @click="selectAllChannels" class="btn btn-sm btn-outline-primary">
                                    <i class="bi bi-check-all"></i> Toutes
                                </button>
                                <button @click="deselectAllChannels" class="btn btn-sm btn-outline-secondary">
                                    <i class="bi bi-x-circle"></i> Aucune
                                </button>
                                <button @click="selectPopularChannels" class="btn btn-sm btn-outline-success">
                                    <i class="bi bi-star"></i> Populaires
                                </button>
                            </div>

                            <!-- Grille de sélection des chaînes -->
                            <div class="channels-grid">
                                <div v-for="channel in channels" :key="channel.id" class="channel-checkbox">
                                    <input type="checkbox" :id="'channel-' + channel.id" v-model="selectedChannels"
                                        :value="channel.id" class="btn-check">
                                    <label :for="'channel-' + channel.id"
                                        class="btn btn-outline-primary d-flex align-items-center channel-label"
                                        :class="{ 'active': selectedChannels.includes(channel.id) }">
                                        <img :src="getChannelIcon(channel.id)" :alt="channel.name"
                                            class="channel-icon me-2" :class="getExtraClassByChannelID(channel.id)">
                                    </label>
                                </div>
                            </div>

                            <small class="text-muted">{{ selectedChannels.length }} chaîne(s) sélectionnée(s)</small>
                        </div>

                        <!-- Actions -->
                        <div class="col-md-3">
                            <button @click="loadAllProgrammes" class="btn btn-success w-100">
                                <i class="bi bi-arrow-clockwise"></i> Actualiser
                            </button>
                            <button @click="resetFilters" class="btn btn-outline-secondary w-100 mt-2">
                                <i class="bi bi-arrow-counterclockwise"></i> Réinitialiser
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div v-if="loading" class="loading-container text-center py-5">
            <div class="spinner-border text-primary" style="width: 3rem; height: 3rem;" role="status">
                <span class="visually-hidden">Chargement...</span>
            </div>
            <p class="mt-3 text-muted">Chargement des programmes...</p>
        </div>

        <div v-else class="programme-table-container">
            <div class="table-header d-flex justify-content-between align-items-center mb-3">
                <h4 class="mb-0">Programmes du {{ formatDisplayDate(selectedDate) }}</h4>
                <span class="badge bg-primary">{{ programmes.length }} programme(s)</span>
            </div>

            <table class="table table-bordered programme-table">
                <thead class="table-dark">
                    <tr>
                        <th class="channel-header">
                            <i class="bi bi-tv"></i> Chaîne
                        </th>
                        <th v-for="pt in 3" :key="pt" class="prime-time-header text-center">
                            <div>
                                <i class="bi bi-clock"></i> Prime Time {{ pt }}
                                <br>
                                <small class="fw-normal">{{ getTimeRange(pt) }}</small>
                            </div>
                        </th>
                    </tr>
                </thead>
                <tbody>
                    <tr v-for="channel in filteredChannels" :key="channel.id" class="channel-row">
                        <td class="channel-cell">
                            <div class="d-flex align-items-center">

                                <img :src="getChannelIcon(channel.id)" :alt="channel.name" class="channel-icon-sm me-2"
                                    :class="getExtraClassByChannelID(channel.id)">
                                <div class="fw-bold">{{ channel.name }}</div>
                            </div>
                        </td>
                        <td v-for="pt in 3" :key="pt" class="programme-cell">
                            <div v-for="programme in getProgrammesForChannelAndPrimeTime(channel.id, pt)"
                                :key="programme.start_time" class="programme-item">
                                <div class="programme-header">
                                    <strong class="programme-title">{{ programme.title }}</strong>
                                    <img :src="programme.icon_url" class="prog-cover"/>
                                    <span class="programme-time badge bg-dark">
                                        {{ formatTime(programme.start_time) }} - {{ formatTime(programme.stop_time) }}
                                    </span>
                                </div>
                                <p class="programme-description">{{ truncateDescription(programme.description) }}</p>
                                <div v-if="programme.category || programme.rating" class="programme-badges">
                                    <span v-if="programme.category" class="badge bg-primary me-1">
                                        {{ programme.category }}
                                    </span>
                                    <span v-if="programme.rating" class="badge bg-warning text-dark">
                                        Âge: {{ programme.rating }}
                                    </span>
                                </div>
                            </div>
                            <div v-if="getProgrammesForChannelAndPrimeTime(channel.id, pt).length === 0"
                                class="text-muted text-center no-programme py-3">
                                <i class="bi bi-eye-slash"></i>
                                <br>
                                Aucun programme
                            </div>
                        </td>
                    </tr>
                </tbody>
            </table>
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
            channels: [
                { id: 'TF1.fr', name: 'TF1', popular: true },
                { id: 'France2.fr', name: 'France 2', popular: true },
                { id: 'France3.fr', name: 'France 3', popular: false },
                { id: 'CanalPlus.fr', name: 'Canal+', popular: true },
                { id: 'Arte.fr', name: 'Arte', popular: false },
                { id: 'M6.fr', name: 'M6', popular: true },
                { id: 'TMC.fr', name: 'TMC', popular: true }
            ],
            channelIcons: {}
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
    },
    methods: {
        /**
         * getExtraClassByChannelID
         * some channel logo need custom style
         * @param channelId 
         */
        getExtraClassByChannelID(channelId) {
            const extra = {
                'France2.fr': 'background-dark',
                'France3.fr': 'background-dark',
            };

            return extra[channelId] || '';
        },
        getChannelIcon(channelId) {
            const channelIcons = {
                'TF1.fr'        : '/assets/channels/tf1.png',
                'France2.fr'    : '/assets/channels/france2.png',
                'France3.fr'    : '/assets/channels/france3.png',
                'CanalPlus.fr'  : '/assets/channels/canalplus.png',
                'Arte.fr'       : '/assets/channels/arte.png',
                'M6.fr'         : '/assets/channels/m6.png',
                'TMC.fr'        : '/assets/channels/tmc.png'
            };

            return channelIcons[channelId] || '/assets/channels/placeholder.png';
        },
        async loadAllProgrammes() {
            this.loading = true;
            try {
                const channelsParam = this.selectedChannels.length > 0 ?
                    this.selectedChannels.join(',') : '';

                const response = await fetch(
                    `https://yaquoicesoir.prigent.site/api/programmes.php?date=${this.selectedDate}&channels=${channelsParam}`
                );
                const data = await response.json();
                this.programmes = data.programmes || [];
            } catch (error) {
                console.error('Erreur de chargement:', error);
                this.programmes = [];
            }
            this.loading = false;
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
            this.loadAllProgrammes();
        },

        getProgrammesForChannelAndPrimeTime(channelId, primeTime) {
            return this.programmes.filter(prog => {
                if (prog.channel_id !== channelId) return false;

                const startHour = new Date(prog.start_time).getHours();
                const endHour = new Date(prog.stop_time).getHours();
                if (endHour-startHour<1) return false;
                switch (primeTime) {
                    case 1: return startHour >= 20 && startHour < 22;
                    case 2: return startHour >= 22;
                    case 3: return startHour < 2;
                    default: return false;
                }
            });
        },

        getTimeRange(primeTime) {
            const ranges = {
                1: '20h50 - 22h40',
                2: '22h40 - 00h00',
                3: '00h00 - 02h00'
            };
            return ranges[primeTime];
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

        truncateDescription(description, maxLength = 320) {
            if (!description) return 'Aucune description disponible';
            return description.length > maxLength ?
                description.substring(0, maxLength) + '...' : description;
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

.controls-card {
    border: none;
    border-radius: 10px;
}

.channels-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(100px, 1fr));

    gap: 1px;
    margin: 10px;
}

.channel-checkbox {
    margin: 0;
}

.channel-checkbox input {
    display: none;
}

.channel-label {
    width: 100%;
    text-align: left;
    transition: all 0.3s ease;
    vertical-align: bottom;
    /* border-radius: 6px; */
    /* background-color: #2c3e50; */
}

.channel-label:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 8px rgba(0, 0, 0, 0.15);
}

.channel-label.active {
    color: white;
    border-bottom: 5px dotted #0d6efd;
}

.channel-icon-sm {
    width: 80px;
    height: 40px;
    object-fit: contain;
}

.channel-icon {
    width: 100px;
}

.channel-icon.background-dark,
.channel-icon-sm.background-dark {
    background-color: lightgray;
}


.channel-placeholder {
    width: 20px;
    height: 20px;
    background: #6c757d;
    color: white;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 12px;
    font-weight: bold;
}

.channel-icon {
    width: 40px;
    height: 40px;
    object-fit: contain;
    border-radius: 6px;
}

.channel-placeholder-lg {
    width: 40px;
    height: 40px;
    background: linear-gradient(135deg, #667eea, #764ba2);
    color: white;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 18px;
    font-weight: bold;
}

.programme-table-container {
    overflow-x: auto;
    border-radius: 10px;
    border: 1px solid #dee2e6;
}

.programme-table {
    min-width: 900px;
    margin: 0;
}

.channel-header {
    background: #2c3e50 !important;
    font-weight: bold;
    width: 200px;
    vertical-align: middle;
}

.prime-time-header {
    background: #34495e !important;
    font-weight: bold;
    min-width: 300px;
}

.channel-cell {
    background: #f8f9fa;
    font-weight: bold;
    vertical-align: middle;
    position: sticky;
    left: 0;
    z-index: 10;
}

.programme-cell {
    vertical-align: top;
    min-height: 180px;
    background: white;
}

.programme-item {
    padding: 15px;
    margin-bottom: 12px;
    border-left: 4px solid #3498db;
    background: linear-gradient(135deg, #f8f9fa, #e9ecef);
    border-radius: 8px;
    transition: all 0.3s ease;
}

.programme-item:hover {
    transform: translateX(5px);
    box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
    background: linear-gradient(135deg, #e3f2fd, #bbdefb);
}

.programme-header {
    display: flex;
    justify-content: between;
    align-items: start;
    margin-bottom: 8px;
    gap: 10px;
}

.programme-title {
    flex: 1;
    color: #2c3e50;
    font-size: 1.1em;
    margin: 0;
}

.programme-time {
    font-size: 0.8em;
    white-space: nowrap;
}

.programme-description {
    font-size: 0.9em;
    color: #555;
    margin-bottom: 10px;
    line-height: 1.4;
}

.programme-badges {
    display: flex;
    flex-wrap: wrap;
    gap: 5px;
}

.no-programme {
    padding: 30px 20px;
    font-style: italic;
    color: #95a5a6;
    background: #fafafa;
    border-radius: 6px;
}

.loading-container {
    background: #f8f9fa;
    border-radius: 10px;
    margin: 20px 0;
}

.table-header {
    padding: 15px;
    background: #f8f9fa;
    border-radius: 8px;
}
.prog-cover {
    max-width: 200px;
}
/* Responsive */
@media (max-width: 768px) {
    .channels-grid {
        grid-template-columns: repeat(2, 1fr);
    }

    .controls-card .card-body .row {
        gap: 15px;
    }

    .controls-card .card-body .col-md-3,
    .controls-card .card-body .col-md-6 {
        width: 100%;
    }
}
</style>