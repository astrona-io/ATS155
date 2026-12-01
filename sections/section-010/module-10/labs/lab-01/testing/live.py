# The lab's own checks. check.py runs this file with wants(), answers(),
# read() and require_file() defined.
KEY = '/var/lib/astrona-lab/addresses.txt'
CLASSES = WORKSPACE + '/classes.txt'


def expected():
    """(address, kind) pairs of the answer key that setup wrote."""
    pairs = [line.split() for line in read(KEY).splitlines() if line.strip()]
    assert len(pairs) == 9, 'The address list is damaged; end the lab and start it again'
    return pairs


def labelled(kinds):
    """Every address of these kinds has its kind in classes.txt."""
    require_file(CLASSES)
    given = answers(CLASSES)
    for address, kind in expected():
        if kind in kinds:
            assert address in given, 'classes.txt has no line for a ' + kind + ' address'
            assert given[address].lower() == kind, 'A ' + kind + ' address has the wrong kind in classes.txt'


if wants('private'):
    labelled({'private'})

if wants('loopback-link-local'):
    labelled({'loopback', 'link-local'})

if wants('documentation'):
    labelled({'documentation'})

if wants('shared-multicast'):
    labelled({'shared', 'multicast'})
