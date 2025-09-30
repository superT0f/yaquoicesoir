export const placeholderImages = {
  film: '/assets/placeholders/film.jpg',
  series: '/assets/placeholders/series.jpg',
  sport: '/assets/placeholders/sport.jpg',
  documentary: '/assets/placeholders/documentary.jpg',
  news: '/assets/placeholders/news.jpg',
  default: '/assets/placeholders/default.jpg'
};

export const getProgrammeImage = (programme, placeholderImages) => {
  if (programme.program_icon_url) {
    return programme.program_icon_url;
  }
  return placeholderImages[programme.category_type] || placeholderImages.default;
};

export const handleImageError = (programme, event, placeholderImages) => {
  event.target.src = placeholderImages[programme.category_type] || placeholderImages.default;
};

export const getChannelIcon = (channelId) => {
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
};