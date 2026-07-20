// SPDX-License-Identifier: GPL-2.0
/*
 * devine-machinery — persist selected cpufreq governor across reboots.
 * Stores selection in /mnt/vendor/persist/devine/cpu_governor
 *
 * Copyright (C) 2026 Devine Machinery <matyxa.belot@gmail.com>
 */

#include <linux/fs.h>
#include <linux/init.h>
#include <linux/kernel.h>
#include <linux/kobject.h>
#include <linux/module.h>
#include <linux/sysfs.h>
#include <linux/uaccess.h>

#define DEVINE_GOV_PERSIST_PATH "/mnt/vendor/persist/devine/cpu_governor"
#define DEVINE_GOV_DEFAULT "schedhorizon"
#define DEVINE_GOV_MAX 32

static char devine_saved_governor[DEVINE_GOV_MAX] = DEVINE_GOV_DEFAULT;
static struct kobject *devine_kobj;

static int devine_write_persist(const char *gov)
{
	struct file *f;
	loff_t pos = 0;
	ssize_t ret;

	f = filp_open(DEVINE_GOV_PERSIST_PATH,
		      O_WRONLY | O_CREAT | O_TRUNC, 0644);
	if (IS_ERR(f))
		return PTR_ERR(f);

	ret = kernel_write(f, gov, strlen(gov), &pos);
	filp_close(f, NULL);
	return ret < 0 ? (int)ret : 0;
}

static int devine_write_gov_path(const char *path, const char *gov)
{
	struct file *f;
	loff_t pos = 0;
	ssize_t ret;

	f = filp_open(path, O_WRONLY, 0);
	if (IS_ERR(f))
		return PTR_ERR(f);

	ret = kernel_write(f, gov, strlen(gov), &pos);
	filp_close(f, NULL);
	return ret < 0 ? (int)ret : 0;
}

static int devine_apply_governor(const char *gov)
{
	/* Cluster policies share cpu0 entry on sm8550 */
	return devine_write_gov_path(
		"/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor", gov);
}

static ssize_t cpu_governor_show(struct kobject *kobj,
				 struct kobj_attribute *attr, char *buf)
{
	return sysfs_emit(buf, "%s\n", devine_saved_governor);
}

static ssize_t cpu_governor_store(struct kobject *kobj,
				  struct kobj_attribute *attr,
				  const char *buf, size_t count)
{
	char gov[DEVINE_GOV_MAX];
	int ret;

	if (count >= sizeof(gov))
		return -EINVAL;

	strscpy(gov, buf, sizeof(gov));
	strim(gov);
	if (!gov[0])
		return -EINVAL;

	ret = devine_apply_governor(gov);
	if (ret)
		return ret;

	strscpy(devine_saved_governor, gov, sizeof(devine_saved_governor));
	devine_write_persist(gov);

	return count;
}

static struct kobj_attribute devine_governor_attr =
	__ATTR(cpu_governor, 0644, cpu_governor_show, cpu_governor_store);

static int __init devine_governor_persist_init(void)
{
	devine_kobj = kobject_create_and_add("devine", kernel_kobj);
	if (!devine_kobj)
		return -ENOMEM;

	if (sysfs_create_file(devine_kobj, &devine_governor_attr.attr)) {
		kobject_put(devine_kobj);
		return -ENOMEM;
	}

	/*
	 * /mnt/vendor/persist is mounted by init later — restore is done by
	 * vendor init (devine_apply_governor.sh) and DevineParts on boot.
	 */
	strscpy(devine_saved_governor, DEVINE_GOV_DEFAULT,
		sizeof(devine_saved_governor));

	return 0;
}

static void __exit devine_governor_persist_exit(void)
{
	if (devine_kobj) {
		sysfs_remove_file(devine_kobj, &devine_governor_attr.attr);
		kobject_put(devine_kobj);
	}
}

late_initcall(devine_governor_persist_init);
module_exit(devine_governor_persist_exit);
MODULE_LICENSE("GPL");
MODULE_AUTHOR("Devine Machinery <matyxa.belot@gmail.com>");
MODULE_DESCRIPTION("devine-machinery cpufreq governor persistence");