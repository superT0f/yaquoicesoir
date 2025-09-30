export const channels = [
  { id: 'TF1.fr', name: 'TF1', popular: true },
  { id: 'France2.fr', name: 'France 2', popular: true },
  { id: 'France3.fr', name: 'France 3', popular: false },
  { id: 'France3.paris-idf.fr', name: 'France 3 Paris', popular: false },
  { id: 'CanalPlus.fr', name: 'Canal+', popular: true },
  { id: 'Arte.fr', name: 'Arte', popular: false },
  { id: 'M6.fr', name: 'M6', popular: true },
  { id: 'TMC.fr', name: 'TMC', popular: true }
];

export const getExtraClassByChannelID = (channelId) => {
  const extra = {
    'France2.fr': 'background-dark',
    'France3.fr': 'background-dark',
    'France3.paris-idf.fr': 'background-dark',
  };
  return extra[channelId] || '';
};

export const getCategoryClass = (categoryType) => {
  const classes = {
    film: 'bg-danger',
    series: 'bg-primary',
    sport: 'bg-success',
    documentary: 'bg-info',
    news: 'bg-secondary',
    default: 'bg-dark'
  };
  return classes[categoryType] || 'bg-dark';
};