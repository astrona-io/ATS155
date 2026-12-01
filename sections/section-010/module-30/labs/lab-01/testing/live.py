# The lab's own checks. check.py runs this file with wants(), answers(),
# read(), require_file(), command() and ip_json() defined.
import ipaddress

KEY = '/var/lib/astrona-lab/route.txt'
REPORT = WORKSPACE + '/report.txt'


def saved_route():
    """The gateway and interface of the default route before setup removed it."""
    parts = read(KEY).split()
    assert len(parts) == 2, 'The saved route is damaged; end the lab and start it again'
    return parts


GATEWAY, DEVICE = saved_route()

if wants('default-route'):
    routes = ip_json('route', 'show', 'default')
    assert routes, 'The host has no default route'
    assert any(route.get('gateway') == GATEWAY and route.get('dev') == DEVICE for route in routes), \
        'No default route goes through the gateway on the right interface'

if wants('ipv6-loopback'):
    found = [info.get('local') for link in ip_json('-6', 'addr', 'show', 'dev', 'lo')
             for info in link.get('addr_info', [])]
    assert '::1' in found, 'lo has no ::1 address'
    assert command(['ping', '-6', '-c', '1', '-W', '2', '::1'], success=False).returncode == 0, 'ping ::1 gets no answer'

if wants('link-local-report'):
    require_file(REPORT)
    value = answers(REPORT).get('linklocal', '')
    assert value, 'report.txt has no linklocal= line'
    value = value.split('/')[0].split('%')[0]
    try:
        given = ipaddress.ip_address(value)
    except ValueError:
        raise AssertionError('The linklocal value in report.txt is not an IPv6 address')
    expected = [ipaddress.ip_address(info['local']) for link in ip_json('-6', 'addr', 'show', 'dev', DEVICE, 'scope', 'link')
                for info in link.get('addr_info', []) if info.get('local')]
    assert given in expected, 'The linklocal value is not the link-local address of the interface that reaches the gateway'
