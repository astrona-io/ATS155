# The lab's own checks. check.py runs this file with wants(), answers(),
# read(), require_file() and ip_json() defined.
import ipaddress

KEY = '/var/lib/astrona-lab/office.txt'
SUBNET = WORKSPACE + '/subnet.txt'


def office():
    """The office network that setup chose, as an IPv4Network."""
    host = read(KEY).strip()
    assert host, 'The office address is damaged; end the lab and start it again'
    return ipaddress.ip_interface(host).network


def given(key):
    """One value of subnet.txt; fails the check when it is missing."""
    require_file(SUBNET)
    values = answers(SUBNET)
    assert values.get(key), 'subnet.txt has no ' + key + '= line'
    return values[key]


def same_address(value, address, prefix):
    """value is the address, written alone or with the right prefix."""
    if '/' in value:
        value, _, length = value.partition('/')
        if length.strip() != str(prefix):
            return False
    try:
        return ipaddress.ip_address(value.strip()) == address
    except ValueError:
        return False


NET = office()
FIRST = NET.network_address + 1

if wants('network-and-broadcast'):
    assert same_address(given('network'), NET.network_address, NET.prefixlen), 'The network address in subnet.txt is wrong'
    assert same_address(given('broadcast'), NET.broadcast_address, NET.prefixlen), 'The broadcast address in subnet.txt is wrong'

if wants('host-range'):
    assert same_address(given('first'), FIRST, NET.prefixlen), 'The first host address in subnet.txt is wrong'
    assert same_address(given('last'), NET.broadcast_address - 1, NET.prefixlen), 'The last host address in subnet.txt is wrong'
    assert given('hosts') == str(NET.num_addresses - 2), 'The number of hosts in subnet.txt is wrong'

if wants('interface-address'):
    found = [(info['local'], info['prefixlen']) for link in ip_json('addr', 'show', 'dev', 'office0')
             for info in link.get('addr_info', []) if info.get('family') == 'inet']
    assert found, 'office0 has no IPv4 address'
    assert (str(FIRST), NET.prefixlen) in found, 'office0 does not have the first host address with the prefix of the office network'

if wants('split'):
    fourth = list(NET.subnets(prefixlen_diff=2))[3]
    assert same_address(given('subnet4'), fourth.network_address, fourth.prefixlen), 'The fourth subnet in subnet.txt is wrong'
