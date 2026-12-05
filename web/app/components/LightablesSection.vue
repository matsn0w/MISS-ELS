<template>
  <UiCard title="Lightables">
    <template #actions>
      <UiButton
        :disabled="availableExtraIds.length === 0"
        @click="addLightable('extra')"
      >
        New extra
      </UiButton>
      <UiButton
        :disabled="availableMiscIds.length === 0"
        @click="addLightable('misc')"
      >
        New misc
      </UiButton>
    </template>

    <UiTable :headers="headers">
      <UiTbody>
        <template v-if="VCF.configuration.lightables.length">
          <UiTr
            v-for="(lightable, index) in VCF.configuration.lightables"
            :key="index"
          >
            <UiTd label="Lightable type" class="font-bold">
              <UiSelect
                class="min-w-24"
                :model-value="lightable.type"
                @update:model-value="
                  changeType(lightable, $event as lightableType)
                "
              >
                <option
                  value="extra"
                  :disabled="availableExtraIds.length === 0"
                >
                  Extra
                </option>
                <option value="misc" :disabled="availableMiscIds.length === 0">
                  Misc
                </option>
              </UiSelect>
            </UiTd>
            <UiTd label="Lightable ID">
              <div class="flex items-center gap-2">
                <UiSelect v-model="lightable.id">
                  <option
                    v-for="id in lightable.type === 'extra'
                      ? extraIds
                      : miscIds"
                    :key="id"
                    :value="id"
                    :disabled="isLightableIdInUse(id)"
                  >
                    {{ id }}
                  </option>
                </UiSelect>
                <span
                  v-if="!lightableIsNotInUseAsStatic(lightable.id)"
                  class="shrink-0 rounded-full bg-gray-200 px-2 py-0.5 text-xs font-semibold text-gray-600 dark:bg-gray-700 dark:text-gray-300"
                  :title="`Players switch it in the statics menu. Stages can use it too; afterwards it goes back to the player's setting.`"
                >
                  static
                </span>
              </div>
            </UiTd>
            <UiTd label="Allow env light">
              <UiCheckbox v-model="lightable.allowEnv">
                <span class="sr-only">Allow env light</span>
              </UiCheckbox>
            </UiTd>
            <UiTd label="Color">
              <div class="flex items-center gap-4">
                <div
                  class="h-8 w-8 shrink-0 rounded-md border-2"
                  :class="
                    lightable.color
                      ? getLightColorClasses(lightable.color)
                      : 'border-transparent'
                  "
                />

                <UiSelect
                  v-model="lightable.color"
                  class="min-w-28"
                  :disabled="!lightable.allowEnv"
                  :title="
                    lightable.allowEnv
                      ? ''
                      : 'You need to allow env light to change the color'
                  "
                >
                  <option :value="null">Choose...</option>
                  <option v-for="color in colors" :key="color" :value="color">
                    {{ color }}
                  </option>
                </UiSelect>
              </div>
            </UiTd>
            <UiTd v-if="isAdvanced" label="Env light offset (X, Y, Z)">
              <div class="flex gap-1">
                <div v-for="axis in axes" :key="axis" class="w-16">
                  <UiInput
                    :model-value="lightable[`offset${axis}`] ?? 0"
                    type="number"
                    step="0.1"
                    class="text-sm"
                    :disabled="!lightable.allowEnv"
                    :aria-label="`Env light offset ${axis} of ${lightable.type} ${lightable.id}`"
                    :title="
                      lightable.allowEnv
                        ? `Moves the reflection along the ${axis} axis`
                        : 'You need to allow env light to set an offset'
                    "
                    @update:model-value="
                      lightable[`offset${axis}`] = Number($event) || 0
                    "
                  />
                </div>
              </div>
            </UiTd>
            <UiTd v-if="isAdvanced" label="Lamp position (X, Y, Z)">
              <div class="flex gap-1">
                <div v-for="axis in axes" :key="axis" class="w-16">
                  <UiInput
                    :model-value="lightable[`position${axis}`] ?? null"
                    type="number"
                    step="0.1"
                    class="text-sm"
                    placeholder="auto"
                    :disabled="!lightable.allowEnv"
                    :aria-label="`Lamp position ${axis} of ${lightable.type} ${lightable.id}`"
                    :title="
                      lightable.allowEnv
                        ? `Where the lamp is, in metres from the vehicle's centre (${axis}). Empty: the light on the model`
                        : 'You need to allow env light to set a position'
                    "
                    @update:model-value="
                      lightable[`position${axis}`] =
                        $event === null ? undefined : Number($event)
                    "
                  />
                </div>
              </div>
            </UiTd>
            <UiTd v-if="isAdvanced" label="Direction">
              <div class="flex w-36 flex-col gap-1">
                <UiSelect
                  v-model="lightable.direction"
                  class="text-sm"
                  :disabled="!lightable.allowEnv"
                  :aria-label="`Direction of ${lightable.type} ${lightable.id}`"
                  :title="
                    lightable.allowEnv
                      ? 'Shines one way instead of all around; rotate turns like a beacon'
                      : 'You need to allow env light to set a direction'
                  "
                >
                  <option :value="undefined">all around</option>
                  <option v-for="d in directions" :key="d" :value="d">
                    {{ d }}
                  </option>
                </UiSelect>
                <div
                  v-if="lightable.allowEnv && lightable.direction === 'rotate'"
                  class="grid grid-cols-[minmax(0,1fr)_minmax(0,1fr)] gap-1"
                >
                  <UiInput
                    :model-value="lightable.rotationSpeed ?? null"
                    type="number"
                    min="1"
                    class="text-sm"
                    placeholder="140"
                    :aria-label="`Rotation speed of ${lightable.type} ${lightable.id}`"
                    title="Turns per minute (default 140). Not used with a bone"
                    @update:model-value="
                      lightable.rotationSpeed =
                        $event === null || Number($event) <= 0
                          ? undefined
                          : Number($event)
                    "
                  />
                  <UiInput
                    :model-value="lightable.rotateWith ?? ''"
                    class="text-sm"
                    placeholder="bone"
                    :aria-label="`Rotate with bone of ${lightable.type} ${lightable.id}`"
                    title="Follows a siren bone the game turns, e.g. siren19. Needs a carcols.meta change, see the docs"
                    @update:model-value="
                      lightable.rotateWith =
                        String($event ?? '').trim() || undefined
                    "
                  />
                </div>
              </div>
            </UiTd>
            <UiTd v-if="isAdvanced" label="ELS controlled">
              <UiCheckbox
                v-model="lightable.enabled"
                title="Off: MISS-ELS doesn't switch this light, e.g. for a light the vehicle controls itself"
              >
                <span class="sr-only">
                  ELS controls {{ lightable.type }} {{ lightable.id }}
                </span>
              </UiCheckbox>
            </UiTd>
            <UiTd>
              <UiButton variant="red" @click="removeLightable(index)">
                <span class="sr-only">Remove lightable</span>
                <XMarkIcon class="h-5 w-5" />
              </UiButton>
            </UiTd>
          </UiTr>
        </template>

        <UiTr v-else>
          <UiTd :colspan="headers.length">
            <em>
              You have not configured any lightables. Create one by clicking the
              '<strong>New extra</strong>' or '<strong>New misc</strong>'
              button.
            </em>
          </UiTd>
        </UiTr>
      </UiTbody>
    </UiTable>
  </UiCard>
</template>

<script setup lang="ts">
import { XMarkIcon } from "@heroicons/vue/24/solid";
import {
  directions,
  type Color,
  type Lightable,
  type lightableType,
} from "~/types/lights";
import { getLightColorClasses } from "~/utils/uiClasses";

const colors: Color[] = ["blue", "amber", "red", "green", "white"];
const axes = ["X", "Y", "Z"] as const;

// offsets, positions, directions and IsElsControlled are rarely needed, so only advanced shows them;
// their values are kept (and exported) in easy mode too
const isAdvanced = useIsAdvanced();
const headers = computed(() => [
  "Lightable type",
  "Lightable ID",
  "Allow env light",
  "Color",
  ...(isAdvanced.value
    ? [
        "Env light offset (X, Y, Z)",
        "Lamp position (X, Y, Z)",
        "Direction",
        "ELS controlled",
      ]
    : []),
  "",
]);

const VCF = useVcfConfiguration();

const removeLightable = (index: number) => {
  VCF.value.configuration.lightables.splice(index, 1);
};

// the "new" buttons and type options are disabled when no ID is left, so an ID
// is always available here
const getNewLightableId = (type: lightableType) =>
  (type === "extra"
    ? availableExtraIds.value[0]
    : availableMiscIds.value[0]) as Lightable["id"];

const changeType = (lightable: Lightable, type: lightableType) => {
  lightable.type = type;
  lightable.id = getNewLightableId(type);
};

const addLightable = (type: lightableType) => {
  VCF.value.configuration.lightables.push({
    type,
    id: getNewLightableId(type),
    enabled: true,
    allowEnv: false,
    color: null,
  });
};
</script>
