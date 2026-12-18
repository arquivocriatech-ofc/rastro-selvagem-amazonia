$ErrorActionPreference = 'Stop'
$models='island_tree_02','island_tree_01','fern_02','calathea_orbifolia_01','shrub_02','grass_medium_02','anthurium_botany_01'
$textures='forest_ground_04','mud_forest','bark_brown_02','wood_planks','worn_corrugated_iron','wood_plank_wall','river_small_rocks','fine_grained_wood','brown_leather','denim_fabric','damp_beach_sand','forest_leaves_03','palm_tree_bark'
function Get-AssetFile($path,$entry) {
 if($path -match '\.\.' -or $entry.url -notlike 'https://dl.polyhaven.org/*'){throw $path}
 if(!(Test-Path -LiteralPath $path)){
 curl.exe -fsSL --max-time 75 --retry 2 -A 'RastroSelvagem/0.1' $entry.url -o $path
 }
 if((Get-FileHash -LiteralPath $path -Algorithm MD5).Hash -ne $entry.md5){throw "MD5 $path"}
}
foreach($id in ($models+$textures)){
 try {
 $dir="Jogo/arte/$id"
 New-Item -ItemType Directory -Force -Path "$dir/textures" | Out-Null
 if(!(Test-Path "Ferramentas/$id.json")){curl.exe -fsSL -A 'RastroSelvagem/0.1' "https://api.polyhaven.com/files/$id" -o "Ferramentas/$id.json"}
 $data=Get-Content "Ferramentas/$id.json" -Raw | ConvertFrom-Json
 if($models -contains $id){
 $entry=$data.gltf.'1k'.gltf
 foreach($item in $entry.include.PSObject.Properties){ Get-AssetFile "$dir/$($item.Name)" $item.Value }
 Get-AssetFile "$dir/$id.gltf" $entry
 }else{
 Get-AssetFile "$dir/color.jpg" $data.Diffuse.'1k'.jpg
 Get-AssetFile "$dir/normal.jpg" $data.nor_gl.'1k'.jpg
 }
 Write-Output "OK $id"
 }catch{Write-Warning "$id $_"}
}
