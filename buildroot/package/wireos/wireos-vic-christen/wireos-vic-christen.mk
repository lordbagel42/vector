################################################################################
#
# wireos-vic-christen
#
# meta-vicos/recipes-extended/vic-christen (anki/vic-christen, autotools).
# Links -lcutils and -lpthread; Called by ankiinit when present.
#
################################################################################

WIREOS_VIC_CHRISTEN_SITE = $(WIREOS_SRC)/anki/vic-christen
WIREOS_VIC_CHRISTEN_SITE_METHOD = local
WIREOS_VIC_CHRISTEN_DEPENDENCIES = libcutils
WIREOS_VIC_CHRISTEN_AUTORECONF = YES

$(eval $(autotools-package))
