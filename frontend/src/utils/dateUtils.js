export const formatTime = (dateTime) => {
  return new Date(dateTime).toLocaleTimeString('fr-FR', {
    hour: '2-digit',
    minute: '2-digit'
  });
};

export const formatDisplayDate = (dateString) => {
  return new Date(dateString).toLocaleDateString('fr-FR', {
    weekday: 'long',
    year: 'numeric',
    month: 'long',
    day: 'numeric'
  });
};

export const truncateDescription = (description, maxLength = 120) => {
  if (!description) return 'Aucune description disponible';
  return description.length > maxLength ?
    description.substring(0, maxLength) + '...' : description;
};