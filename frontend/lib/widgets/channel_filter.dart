import 'package:flutter/material.dart';

class ChannelFilter extends StatefulWidget {
  final Set<String> selectedChannels;
  final ValueChanged<Set<String>> onFilterChanged;
  final List<String> availableChannels;

  const ChannelFilter({
    super.key,
    required this.selectedChannels,
    required this.onFilterChanged,
    required this.availableChannels,
  });

  @override
  State<ChannelFilter> createState() => _ChannelFilterState();
}

class _ChannelFilterState extends State<ChannelFilter> {
  late Set<String> _tempSelectedChannels;

  @override
  void initState() {
    super.initState();
    _tempSelectedChannels = Set.from(widget.selectedChannels);
  }

  void _showFilterDialog(BuildContext context) {
    // Resync with the current selection (it may have changed externally)
    _tempSelectedChannels = Set.from(widget.selectedChannels);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filtrer par chaîne',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Sélectionnez les chaînes à afficher :'),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.availableChannels.map((channel) {
                      final isSelected =
                          _tempSelectedChannels.contains(channel);
                      return FilterChip(
                        label: Text(channel),
                        selected: isSelected,
                        onSelected: (selected) {
                          setModalState(() {
                            if (selected) {
                              _tempSelectedChannels.add(channel);
                            } else {
                              _tempSelectedChannels.remove(channel);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setModalState(() {
                              _tempSelectedChannels.clear();
                            });
                          },
                          child: const Text('Tout désélectionner'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            widget.onFilterChanged(_tempSelectedChannels);
                            Navigator.pop(context);
                          },
                          child: const Text('Appliquer'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Badge(
        isLabelVisible: widget.selectedChannels.isNotEmpty,
        label: Text(widget.selectedChannels.length.toString()),
        child: const Icon(Icons.filter_list),
      ),
      onPressed: () => _showFilterDialog(context),
      tooltip: 'Filtrer par chaîne',
      enableFeedback: true,
    );
  }
}
