complete -c mdig -e
complete -c mdig -f
complete -c mdig -s m -l mode -x -a 'dns doh all' -d 'Query mode (default: dns)'
complete -c mdig -s t -l timeout -x -a '2 3 5 10' -d 'Per-query timeout in seconds (default: 3)'
complete -c mdig -d 'Concurrent DNS and DoH A/AAAA lookup with answer-set grouping'
